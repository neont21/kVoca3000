import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/ui/account/view_models/account_sync_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_view_model.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 계정 인증(Google·Apple) 및 클라우드 양방향 동기화 상태를 제공하는 수동 [NotifierProvider]입니다.
final NotifierProvider<AccountSyncViewModel, AccountSyncUiState>
accountSyncViewModelProvider =
    NotifierProvider<AccountSyncViewModel, AccountSyncUiState>(
      AccountSyncViewModel.new,
    );

/// Google·Apple 소셜 로그인, 로그인 직후 백그라운드 초기 양방향 동기화, 수동 동기화,
/// 로그아웃 및 계정 탈퇴 흐름을 조율하는 ViewModel입니다.
final class AccountSyncViewModel extends Notifier<AccountSyncUiState> {
  Future<void>? _pendingInitialSync;

  @override
  AccountSyncUiState build() {
    ref.listen(authUserStreamProvider, (previous, next) {
      if (!next.hasValue) {
        return;
      }
      final latestUser = next.value;
      state = state.copyWith(
        user: latestUser,
        clearUser: latestUser == null,
      );
    });

    final initialUser = ref.read(authServiceProvider).currentUser;
    return AccountSyncUiState(user: initialUser);
  }

  /// 테스트에서 소셜 로그인 직후 백그라운드로 실행된 초기 동기화 완료를 대기할 때 사용합니다.
  @visibleForTesting
  Future<void> waitForPendingInitialSync() async {
    await _pendingInitialSync;
  }

  /// 바텀시트를 닫을 때 직전 성공·오류 안내 배너(callout)와 강제 로그아웃 플래그를 초기화합니다.
  void clearFeedback() {
    if (state.statusMessage == null &&
        state.errorMessage == null &&
        !state.canForceSignOut) {
      return;
    }
    state = state.copyWith(
      clearStatusMessage: true,
      clearErrorMessage: true,
      canForceSignOut: false,
    );
  }

  /// Google 소셜 로그인을 수행하고, 성공 시 초기 클라우드 동기화를 백그라운드로 시작합니다.
  ///
  /// 인증에 성공하면 초기 동기화 완료를 기다리지 않고 즉시 `true`를 반환합니다.
  Future<bool> signInWithGoogle() {
    return _runSocialSignIn(
      () => ref.read(authServiceProvider).signInWithGoogle(),
    );
  }

  /// Apple 소셜 로그인을 수행하고, 성공 시 초기 클라우드 동기화를 백그라운드로 시작합니다.
  ///
  /// 인증에 성공하면 초기 동기화 완료를 기다리지 않고 즉시 `true`를 반환합니다.
  Future<bool> signInWithApple() {
    return _runSocialSignIn(
      () => ref.read(authServiceProvider).signInWithApple(),
    );
  }

  /// 현재 로그인된 계정의 학습 진도·구문 풀이·옵션·학습 기록을 양방향 동기화합니다.
  ///
  /// [isInitialSignIn]이 `true`이면 로그인 직후 자동 연동 맥락에 맞는 안내 문구를 표시합니다.
  Future<void> syncNow({bool isInitialSignIn = false}) async {
    final activeUser = state.user ?? ref.read(authServiceProvider).currentUser;
    if (activeUser == null || state.isBusy) {
      return;
    }

    state = state.copyWith(
      user: activeUser,
      isBusy: true,
      clearStatusMessage: true,
      clearErrorMessage: true,
      canForceSignOut: false,
    );
    ref.read(autoSyncCoordinatorProvider).cancelScheduledBackup();

    final syncResult = await ref
        .read(syncUserDataUseCaseProvider)
        .execute(userId: activeUser.userId);
    switch (syncResult) {
      case Ok(:final value):
        // 원격에서 내려받은 최신 옵션·진도·일별 기록이 모든 탭에 즉시 반영되도록 무효화합니다.
        _invalidateLearningTabs();
        final statusMessage = switch ((
          isInitialSignIn,
          value.totalSyncedRecords > 0,
        )) {
          (true, true) =>
            '계정이 연동되었고 학습 기록 ${value.totalSyncedRecords}건을 동기화했습니다.',
          (true, false) => '계정이 성공적으로 연동되었습니다.',
          (false, true) =>
            '클라우드 동기화를 완료했습니다. (${value.totalSyncedRecords}건 반영)',
          (false, false) => '이미 최신 상태입니다.',
        };
        state = state.copyWith(
          isBusy: false,
          lastSyncSummary: value,
          statusMessage: statusMessage,
        );
      case Error(:final error):
        state = state.copyWith(
          isBusy: false,
          errorMessage: error is AppException
              ? error.userMessage
              : '클라우드 동기화 중 오류가 발생했습니다.',
        );
    }
  }

  /// 현재 계정의 미동기화 학습 기록을 클라우드에 반영한 뒤 로그아웃합니다.
  ///
  /// - [force]가 `false`(기본)이고 동기화에 실패한 경우:
  ///   - 로컬에 미동기화 변경(`isDirty`)이 없으면 유실 위험이 없으므로 바로 로그아웃을 진행합니다.
  ///   - 로컬에 미동기화 변경이 남아 있으면 1차로 로그아웃을 중단하고
  ///     `canForceSignOut = true`로 설정해 사용자가 강제 로그아웃을 선택할 수 있게 합니다.
  /// - [force]가 `true`이면 동기화를 건너뛰고 즉시 로그아웃 및 로컬 데이터 초기화를 수행합니다.
  Future<void> signOut({bool force = false}) async {
    final activeUser = state.user ?? ref.read(authServiceProvider).currentUser;
    if (activeUser == null || state.isBusy) {
      return;
    }
    state = state.copyWith(
      isBusy: true,
      clearStatusMessage: true,
      clearErrorMessage: true,
      canForceSignOut: false,
    );
    ref.read(autoSyncCoordinatorProvider).cancelScheduledBackup();

    final syncUseCase = ref.read(syncUserDataUseCaseProvider);
    var skippedSyncWithoutLoss = false;

    if (!force) {
      final syncResult = await syncUseCase.execute(userId: activeUser.userId);
      switch (syncResult) {
        case Ok():
          break;
        case Error():
          final pendingResult = await syncUseCase.hasPendingLocalChanges();
          final hasPendingLocalChanges = switch (pendingResult) {
            Ok(:final value) => value,
            Error() => true,
          };
          if (hasPendingLocalChanges) {
            state = state.copyWith(
              isBusy: false,
              canForceSignOut: true,
              errorMessage:
                  '클라우드 동기화에 실패해 로그아웃을 중단했습니다. 네트워크를 확인하거나, 미동기화 기록을 버리고 강제 로그아웃할 수 있습니다.',
            );
            return;
          }
          skippedSyncWithoutLoss = true;
      }
    }

    try {
      await ref.read(authServiceProvider).signOut();
      final clearResult = await syncUseCase.clearLocalUserData();
      switch (clearResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      _invalidateLearningTabs();
      final completedMessage = force
          ? '미동기화 기록을 정리하고 강제 로그아웃했습니다.'
          : (skippedSyncWithoutLoss
                ? '미동기화 변경 사항이 없어 바로 로그아웃했습니다.'
                : '학습 기록을 계정에 보관한 뒤 로그아웃했습니다.');
      state = AccountSyncUiState(
        user: null,
        statusMessage: completedMessage,
      );
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '로그아웃 중 오류가 발생했습니다.',
      );
    }
  }

  /// 현재 로그인된 계정의 클라우드 학습 데이터와 인증 계정, 로컬 사용자 기록을 모두 삭제합니다.
  ///
  /// `requires-recent-login` 예외로 인해 Firestore 데이터만 선삭제되는 부분 실패를 방지하기 위해
  /// 반드시 `소셜 재인증 → Firestore 삭제 → Auth 계정 삭제 → 로컬 초기화` 순으로 실행합니다.
  Future<void> deleteAccount() async {
    final activeUser = state.user ?? ref.read(authServiceProvider).currentUser;
    if (activeUser == null || state.isBusy) {
      return;
    }
    state = state.copyWith(
      isBusy: true,
      clearStatusMessage: true,
      clearErrorMessage: true,
    );
    ref.read(autoSyncCoordinatorProvider).cancelScheduledBackup();

    // 1단계: 클라우드 데이터를 건드리기 전에 소셜 재인증으로 최신 인증 세션을 확보합니다.
    final authService = ref.read(authServiceProvider);
    try {
      await authService.reauthenticate();
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
      return;
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '본인 확인에 실패해 계정 탈퇴를 중단했습니다.',
      );
      return;
    }

    // 2단계: Sign in with Apple 등 외부 공급자 토큰 폐기(/auth/revoke)를 선행합니다.
    // 토큰 폐기가 실패하면 Firestore 데이터를 삭제하지 않고 즉시 중단해 부분 실패를 방지합니다.
    try {
      await authService.revokeExternalTokenIfNeeded();
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
      return;
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '외부 계정 연결 해제에 실패해 계정 탈퇴를 중단했습니다.',
      );
      return;
    }

    // 3단계: Firestore 원격 학습 데이터 영구 삭제
    final syncUseCase = ref.read(syncUserDataUseCaseProvider);
    final remoteDeleteResult = await syncUseCase.deleteAllRemoteUserData(
      userId: activeUser.userId,
    );
    switch (remoteDeleteResult) {
      case Ok():
        break;
      case Error(:final error):
        state = state.copyWith(
          isBusy: false,
          errorMessage: error is AppException
              ? error.userMessage
              : '클라우드 학습 데이터 삭제 중 오류가 발생했습니다. 인터넷 연결을 확인해 주세요.',
        );
        return;
    }

    // 4단계: Firebase Auth 계정 삭제 및 로컬 사용자 데이터 초기화
    try {
      await authService.deleteAccount();
      final clearResult = await syncUseCase.clearLocalUserData();
      switch (clearResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      _invalidateLearningTabs();
      state = const AccountSyncUiState(
        user: null,
        statusMessage: '계정과 모든 학습 기록이 안전하게 삭제되었습니다.',
      );
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '계정 탈퇴 처리 중 오류가 발생했습니다.',
      );
    }
  }

  void _invalidateLearningTabs() {
    ref.invalidate(homeViewModelProvider);
    ref.invalidate(vocabTrackViewModelProvider);
    ref.invalidate(grammarTrackViewModelProvider);
  }

  Future<bool> _runSocialSignIn(Future<AuthUser> Function() action) async {
    if (state.isBusy) {
      return false;
    }
    state = state.copyWith(
      isBusy: true,
      clearStatusMessage: true,
      clearErrorMessage: true,
    );
    try {
      final signedInUser = await action();
      state = state.copyWith(user: signedInUser, isBusy: false);
      // 로그인 직후 초기 동기화는 UI를 차단하지 않도록 백그라운드에서 비동기 실행합니다.
      final syncFuture = syncNow(isInitialSignIn: true);
      _pendingInitialSync = syncFuture;
      unawaited(
        syncFuture.whenComplete(() {
          if (identical(_pendingInitialSync, syncFuture)) {
            _pendingInitialSync = null;
          }
        }),
      );
      return true;
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
      return false;
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '로그인 중 오류가 발생했습니다.',
      );
      return false;
    }
  }
}
