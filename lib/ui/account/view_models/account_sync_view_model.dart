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

/// Google·Apple 소셜 로그인, 로그인 직후 자동 양방향 동기화, 수동 동기화,
/// 로그아웃 및 계정 탈퇴 흐름을 조율하는 ViewModel입니다.
final class AccountSyncViewModel extends Notifier<AccountSyncUiState> {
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

  /// 바텀시트를 닫을 때 직전 성공·오류 안내 배너(callout)를 초기화합니다.
  void clearFeedback() {
    if (state.statusMessage == null && state.errorMessage == null) {
      return;
    }
    state = state.copyWith(
      clearStatusMessage: true,
      clearErrorMessage: true,
    );
  }

  /// Google 소셜 로그인을 수행하고, 성공 시 즉시 클라우드 양방향 동기화를 실행합니다.
  Future<void> signInWithGoogle() async {
    await _runSocialSignIn(
      () => ref.read(authServiceProvider).signInWithGoogle(),
    );
  }

  /// Apple 소셜 로그인을 수행하고, 성공 시 즉시 클라우드 양방향 동기화를 실행합니다.
  Future<void> signInWithApple() async {
    await _runSocialSignIn(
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

  /// 현재 계정의 미동기화 학습 기록을 클라우드에 완전히 반영한 뒤 로그아웃합니다.
  ///
  /// 오프라인 상태이거나 클라우드 동기화에 실패하면 기록 보호를 위해 로그아웃을 중단합니다.
  /// 동기화 및 로그아웃이 성공하면 기기의 사용자 학습 데이터만 초기화하여
  /// 깨끗한 비회원 상태로 전환합니다(정적 어휘·구문 번들은 유지).
  Future<void> signOut() async {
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

    final syncUseCase = ref.read(syncUserDataUseCaseProvider);
    final syncResult = await syncUseCase.execute(userId: activeUser.userId);
    switch (syncResult) {
      case Ok():
        break;
      case Error():
        state = state.copyWith(
          isBusy: false,
          errorMessage:
              '인터넷에 연결된 상태에서만 로그아웃할 수 있습니다. 학습 기록을 계정에 안전하게 동기화한 뒤 다시 시도해 주세요.',
        );
        return;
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
      state = const AccountSyncUiState(
        user: null,
        statusMessage: '학습 기록을 계정에 보관한 뒤 로그아웃했습니다.',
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
    try {
      await ref.read(authServiceProvider).reauthenticate();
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

    // 2단계: Firestore 원격 학습 데이터 영구 삭제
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

    // 3단계: Firebase Auth 계정 삭제 및 로컬 사용자 데이터 초기화
    try {
      await ref.read(authServiceProvider).deleteAccount();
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

  Future<void> _runSocialSignIn(Future<AuthUser> Function() action) async {
    if (state.isBusy) {
      return;
    }
    state = state.copyWith(
      isBusy: true,
      clearStatusMessage: true,
      clearErrorMessage: true,
    );
    try {
      final signedInUser = await action();
      state = state.copyWith(user: signedInUser, isBusy: false);
      await syncNow(isInitialSignIn: true);
    } on AppException catch (error) {
      state = state.copyWith(isBusy: false, errorMessage: error.userMessage);
    } on Exception {
      state = state.copyWith(
        isBusy: false,
        errorMessage: '로그인 중 오류가 발생했습니다.',
      );
    }
  }
}
