import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter/foundation.dart';

/// Firebase App Check 활성화 호출을 추상화한 콜백 시그니처입니다.
typedef AppCheckActivator =
    Future<void> Function({
      WebProvider? providerWeb,
      required AndroidAppCheckProvider providerAndroid,
      required AppleAppCheckProvider providerApple,
    });

/// Android(Play Integrity)·iOS(App Attest)·Web(Fraud Defense / reCAPTCHA Enterprise)
/// 플랫폼별 Firebase App Check 초기화를 조율하는 부트스트랩 유틸리티입니다.
abstract final class AppCheckBootstrap {
  /// 빌드 타임 `--dart-define=APP_CHECK_WEB_RECAPTCHA_SITE_KEY=...`로 주입받는
  /// 웹 Fraud Defense(reCAPTCHA Enterprise) 공개 사이트 키입니다.
  static const String webRecaptchaSiteKey = String.fromEnvironment(
    'APP_CHECK_WEB_RECAPTCHA_SITE_KEY',
  );

  /// 빌드 모드에 맞는 Android App Check 프로바이더를 반환합니다.
  static AndroidAppCheckProvider resolveAndroidProvider({
    required bool isReleaseMode,
  }) {
    return isReleaseMode
        ? const AndroidPlayIntegrityProvider()
        : const AndroidDebugProvider();
  }

  /// 빌드 모드에 맞는 Apple(iOS·iPadOS) App Check 프로바이더를 반환합니다.
  static AppleAppCheckProvider resolveAppleProvider({
    required bool isReleaseMode,
  }) {
    return isReleaseMode
        ? const AppleAppAttestWithDeviceCheckFallbackProvider()
        : const AppleDebugProvider();
  }

  /// 웹 Fraud Defense(reCAPTCHA Enterprise) 사이트 키가 유효하면
  /// [ReCaptchaEnterpriseProvider]를, 비어 있으면 `null`을 반환합니다.
  static WebProvider? resolveWebProvider({required String recaptchaSiteKey}) {
    final trimmedKey = recaptchaSiteKey.trim();
    if (trimmedKey.isEmpty) {
      return null;
    }
    return ReCaptchaEnterpriseProvider(trimmedKey);
  }

  /// 현재 플랫폼과 빌드 설정에 맞춰 Firebase App Check를 활성화합니다.
  ///
  /// - 웹 환경에서 reCAPTCHA 사이트 키가 주입되지 않은 로컬 개발 시에는 활성화를 건너뜁니다.
  /// - 오프라인 상태나 일시적 플랫폼 오류로 활성화에 실패하더라도 오프라인 우선 앱 부팅은
  ///   차단하지 않고 정상 진행합니다.
  static Future<bool> activateIfConfigured({
    AppCheckActivator? activator,
    bool? isWeb,
    bool? isReleaseMode,
    String? recaptchaSiteKey,
  }) async {
    final resolvedIsWeb = isWeb ?? kIsWeb;
    final resolvedIsRelease = isReleaseMode ?? kReleaseMode;
    final resolvedSiteKey = recaptchaSiteKey ?? webRecaptchaSiteKey;
    final webProvider = resolveWebProvider(recaptchaSiteKey: resolvedSiteKey);

    if (resolvedIsWeb && webProvider == null) {
      return false;
    }

    final invokeActivate = activator ?? _defaultActivate;
    try {
      await invokeActivate(
        providerWeb: webProvider,
        providerAndroid: resolveAndroidProvider(
          isReleaseMode: resolvedIsRelease,
        ),
        providerApple: resolveAppleProvider(isReleaseMode: resolvedIsRelease),
      );
      return true;
    } on Object {
      // 오프라인·네트워크 장애 시에도 로컬 학습 기능은 즉시 실행되어야 합니다.
      return false;
    }
  }

  static Future<void> _defaultActivate({
    WebProvider? providerWeb,
    required AndroidAppCheckProvider providerAndroid,
    required AppleAppCheckProvider providerApple,
  }) {
    return FirebaseAppCheck.instance.activate(
      providerWeb: providerWeb,
      providerAndroid: providerAndroid,
      providerApple: providerApple,
    );
  }
}
