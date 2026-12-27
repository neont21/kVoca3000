import 'dart:convert';
import 'dart:math' as math;

import 'package:cloud_functions/cloud_functions.dart';
import 'package:crypto/crypto.dart';
import 'package:firebase_auth/firebase_auth.dart' as firebase_auth;
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Firebase Web OAuth Client ID (`google-services.json`의 `client_type: 3`).
///
/// Android에서 `google_sign_in` 7.x가 `idToken`을 안정적으로 발급받기 위해 사용합니다.
const String _googleServerClientId =
    '133371882448-4i5crdfothekhdq0on8d79rem6orlddm.apps.googleusercontent.com';

/// Apple 토큰 폐기 Cloud Function 리전 (`asia-northeast3`, 서울).
const String _functionsRegion = 'asia-northeast3';

/// iOS·iPadOS Sign in with Apple 번들 Client ID.
const String _appleBundleClientId = 'com.neonsigntrap.kVoca3000';

/// Firebase Authentication + Google Sign-In(v7) + Sign in with Apple을 통합 감싸는 인증 서비스입니다.
final class FirebaseAuthService implements AuthService {
  /// [firebaseAuth] 및 [firebaseFunctions] 인스턴스를 주입받아 [FirebaseAuthService]를 생성합니다.
  FirebaseAuthService({
    firebase_auth.FirebaseAuth? firebaseAuth,
    FirebaseFunctions? firebaseFunctions,
  }) : _firebaseAuth = firebaseAuth ?? firebase_auth.FirebaseAuth.instance,
       _firebaseFunctions =
           firebaseFunctions ??
           FirebaseFunctions.instanceFor(region: _functionsRegion);

  final firebase_auth.FirebaseAuth _firebaseAuth;
  final FirebaseFunctions _firebaseFunctions;
  bool _isGoogleSignInInitialized = false;
  String? _pendingAppleAuthorizationCode;

  @override
  AuthUser? get currentUser => _mapUser(_firebaseAuth.currentUser);

  @override
  Stream<AuthUser?> watchUser() {
    return _firebaseAuth.authStateChanges().map(_mapUser);
  }

  @override
  Future<AuthUser> signInWithGoogle() async {
    try {
      final firebase_auth.UserCredential credential;
      if (kIsWeb) {
        // Web에서는 GoogleSignIn.initialize() 없이 Firebase Auth 팝업으로 안전하게 처리합니다.
        credential = await _firebaseAuth.signInWithPopup(
          firebase_auth.GoogleAuthProvider(),
        );
      } else {
        final oauthCredential = await _obtainNativeGoogleCredential();
        credential = await _firebaseAuth.signInWithCredential(oauthCredential);
      }

      final mapped = _mapUser(credential.user);
      if (mapped == null) {
        throw const RemoteServiceException(
          userMessage: 'Google 로그인 사용자 정보를 확인할 수 없습니다.',
        );
      }
      return mapped;
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw RemoteServiceException(
          userMessage: 'Google 로그인이 취소되었습니다.',
          cause: error,
        );
      }
      throw RemoteServiceException(
        userMessage: 'Google 로그인 중 오류가 발생했습니다. (${error.code.name})',
        cause: error,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw RemoteServiceException(
        userMessage: _localizeAuthError(error.code),
        cause: error,
      );
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: 'Google 로그인 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<AuthUser> signInWithApple() async {
    try {
      final firebase_auth.UserCredential credential;
      final isAppleNativePlatform =
          !kIsWeb &&
          (defaultTargetPlatform == TargetPlatform.iOS ||
              defaultTargetPlatform == TargetPlatform.macOS);

      if (isAppleNativePlatform) {
        final nativeApple = await _obtainNativeAppleCredential();
        credential = await _firebaseAuth.signInWithCredential(
          nativeApple.credential,
        );
      } else {
        final provider = firebase_auth.AppleAuthProvider()
          ..addScope('email')
          ..addScope('name');
        credential = kIsWeb
            ? await _firebaseAuth.signInWithPopup(provider)
            : await _firebaseAuth.signInWithProvider(provider);
      }

      final mapped = _mapUser(credential.user);
      if (mapped == null) {
        throw const RemoteServiceException(
          userMessage: 'Apple 로그인 사용자 정보를 확인할 수 없습니다.',
        );
      }
      return mapped;
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw RemoteServiceException(
          userMessage: 'Apple 로그인이 취소되었습니다.',
          cause: error,
        );
      }
      throw RemoteServiceException(
        userMessage: 'Apple 로그인 중 오류가 발생했습니다. (${error.code.name})',
        cause: error,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw RemoteServiceException(
        userMessage: _localizeAuthError(error.code),
        cause: error,
      );
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: 'Apple 로그인 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<void> signOut() async {
    _pendingAppleAuthorizationCode = null;
    try {
      if (!kIsWeb && _isGoogleSignInInitialized) {
        await GoogleSignIn.instance.signOut();
      }
      await _firebaseAuth.signOut();
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: '로그아웃 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<void> reauthenticate() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) {
      return;
    }

    final providerId = user.providerData.firstOrNull?.providerId;
    try {
      switch (providerId) {
        case 'google.com':
          if (kIsWeb) {
            await user.reauthenticateWithPopup(
              firebase_auth.GoogleAuthProvider(),
            );
          } else {
            final oauthCredential = await _obtainNativeGoogleCredential();
            await user.reauthenticateWithCredential(oauthCredential);
          }
        case 'apple.com':
          final isAppleNativePlatform =
              !kIsWeb &&
              (defaultTargetPlatform == TargetPlatform.iOS ||
                  defaultTargetPlatform == TargetPlatform.macOS);
          if (isAppleNativePlatform) {
            final nativeApple = await _obtainNativeAppleCredential();
            await user.reauthenticateWithCredential(nativeApple.credential);
            _pendingAppleAuthorizationCode = nativeApple.authorizationCode;
          } else {
            final provider = firebase_auth.AppleAuthProvider()
              ..addScope('email')
              ..addScope('name');
            if (kIsWeb) {
              await user.reauthenticateWithPopup(provider);
            } else {
              await user.reauthenticateWithProvider(provider);
            }
          }
        default:
          throw const RemoteServiceException(
            userMessage: '본인 재인증을 지원하지 않는 계정 유형입니다. 다시 로그인한 뒤 시도해 주세요.',
          );
      }
    } on GoogleSignInException catch (error) {
      if (error.code == GoogleSignInExceptionCode.canceled) {
        throw RemoteServiceException(
          userMessage: '본인 확인(Google 재인증)이 취소되었습니다.',
          cause: error,
        );
      }
      throw RemoteServiceException(
        userMessage: 'Google 재인증 중 오류가 발생했습니다. (${error.code.name})',
        cause: error,
      );
    } on SignInWithAppleAuthorizationException catch (error) {
      if (error.code == AuthorizationErrorCode.canceled) {
        throw RemoteServiceException(
          userMessage: '본인 확인(Apple 재인증)이 취소되었습니다.',
          cause: error,
        );
      }
      throw RemoteServiceException(
        userMessage: 'Apple 재인증 중 오류가 발생했습니다. (${error.code.name})',
        cause: error,
      );
    } on firebase_auth.FirebaseAuthException catch (error) {
      throw RemoteServiceException(
        userMessage: _localizeAuthError(error.code),
        cause: error,
      );
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: '본인 재인증 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<void> revokeExternalTokenIfNeeded() async {
    final authorizationCode = _pendingAppleAuthorizationCode?.trim();
    _pendingAppleAuthorizationCode = null;
    if (authorizationCode == null || authorizationCode.isEmpty) {
      return;
    }

    try {
      final callable = _firebaseFunctions.httpsCallable('revokeAppleToken');
      await callable.call<Map<String, dynamic>>(<String, Object>{
        'authorizationCode': authorizationCode,
        'clientId': _appleBundleClientId,
      });
    } on FirebaseFunctionsException catch (error) {
      throw RemoteServiceException(
        userMessage: 'Apple 계정 연결 해제 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.',
        cause: error,
      );
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: 'Apple 계정 연결 해제 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<void> deleteAccount() async {
    _pendingAppleAuthorizationCode = null;
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        return;
      }
      await user.delete();
      if (!kIsWeb && _isGoogleSignInInitialized) {
        await GoogleSignIn.instance.signOut();
      }
    } on firebase_auth.FirebaseAuthException catch (error) {
      if (error.code == 'requires-recent-login') {
        throw RemoteServiceException(
          userMessage: '보안을 위해 다시 로그인한 뒤 계정 탈퇴를 진행해 주세요.',
          cause: error,
        );
      }
      throw RemoteServiceException(
        userMessage: _localizeAuthError(error.code),
        cause: error,
      );
    } on Exception catch (error) {
      throw RemoteServiceException(
        userMessage: '계정 탈퇴 처리 중 오류가 발생했습니다.',
        cause: error,
      );
    }
  }

  Future<firebase_auth.OAuthCredential> _obtainNativeGoogleCredential() async {
    await _ensureGoogleSignInInitialized();
    final googleAccount = await GoogleSignIn.instance.authenticate();
    final idToken = googleAccount.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw const RemoteServiceException(
        userMessage: 'Google 인증 토큰을 발급받지 못했습니다.',
      );
    }
    return firebase_auth.GoogleAuthProvider.credential(idToken: idToken);
  }

  Future<({firebase_auth.OAuthCredential credential, String authorizationCode})>
  _obtainNativeAppleCredential() async {
    final rawNonce = _generateCryptographicNonce();
    final hashedNonce = sha256.convert(utf8.encode(rawNonce)).toString();
    final appleCredential = await SignInWithApple.getAppleIDCredential(
      scopes: <AppleIDAuthorizationScopes>[
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
      nonce: hashedNonce,
    );
    final identityToken = appleCredential.identityToken;
    if (identityToken == null || identityToken.isEmpty) {
      throw const RemoteServiceException(
        userMessage: 'Apple 인증 토큰을 발급받지 못했습니다.',
      );
    }
    return (
      credential: firebase_auth.OAuthProvider('apple.com').credential(
        idToken: identityToken,
        rawNonce: rawNonce,
      ),
      authorizationCode: appleCredential.authorizationCode,
    );
  }

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_isGoogleSignInInitialized) {
      return;
    }
    await GoogleSignIn.instance.initialize(
      serverClientId: _googleServerClientId,
    );
    _isGoogleSignInInitialized = true;
  }

  String _generateCryptographicNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = math.Random.secure();
    return List<String>.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  AuthUser? _mapUser(firebase_auth.User? user) {
    if (user == null) {
      return null;
    }
    final providerId = user.providerData.firstOrNull?.providerId;
    final providerLabel = switch (providerId) {
      'google.com' => 'Google',
      'apple.com' => 'Apple',
      _ => null,
    };
    return AuthUser(
      userId: user.uid,
      email: user.email,
      displayName: user.displayName,
      providerLabel: providerLabel,
    );
  }

  String _localizeAuthError(String code) {
    return switch (code) {
      'account-exists-with-different-credential' =>
        '이미 다른 소셜 계정으로 가입된 이메일입니다. 기존 계정으로 로그인해 주세요.',
      'popup-closed-by-user' => '로그인 창이 닫혀 취소되었습니다.',
      'network-request-failed' => '네트워크 연결을 확인해 주세요.',
      'too-many-requests' => '요청이 너무 많습니다. 잠시 후 다시 시도해 주세요.',
      'user-disabled' => '비활성화된 계정입니다. 관리자에게 문의해 주세요.',
      'user-mismatch' =>
        '현재 로그인된 계정과 다른 계정이 선택되었습니다. 동일한 계정으로 다시 인증해 주세요.',
      _ => '인증 처리 중 오류가 발생했습니다. ($code)',
    };
  }
}
