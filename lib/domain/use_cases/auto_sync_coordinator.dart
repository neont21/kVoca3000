import 'dart:async';

import 'package:k_voca_3000/data/services/remote/network_status_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 로그인 사용자의 백그라운드 자동 Pull 및 학습·생명주기 기반 자동 클라우드 백업을 조율합니다.
///
/// - **앱 시작 시 ([syncOnAppStart])**: 로그인 + 온라인 상태라면 Pull-First 양방향 동기화를 1회 수행해
///   다른 기기에서 학습한 최신 기록을 반영합니다.
/// - **학습 중 디바운스 ([scheduleDebouncedBackup])**: 마지막 로컬 변경 후 [debounceDuration] 동안
///   추가 변경이 없으면 미동기화 레코드가 있을 때만 1회 백업합니다.
/// - **세션 완료 / 백그라운드 전환 ([syncIfPending])**: 예약된 디바운스를 취소하고,
///   로컬 DB에 미동기화 변경(`isDirty`)이 있을 때만 즉시 1회 백업합니다.
/// - **단일 실행(Single-Flight) 및 무중단 처리**: 동시 동기화를 방지하며, 오프라인이나
///   일시적 네트워크 장애 시 예외를 전파하지 않고 조용히 종료해 학습 흐름을 방해하지 않습니다.
final class AutoSyncCoordinator {
  /// [AutoSyncCoordinator] 인스턴스를 생성합니다.
  AutoSyncCoordinator({
    required this._authService,
    required this._networkStatusService,
    required this._syncUserDataUseCase,
    this.debounceDuration = defaultDebounceDuration,
    this.onSyncCompleted,
  });

  /// 학습 중 로컬 변경 누적 시 자동 백업을 지연시키는 기본 디바운스 시간.
  static const Duration defaultDebounceDuration = Duration(seconds: 20);

  final AuthService _authService;
  final NetworkStatusService _networkStatusService;
  final SyncUserDataUseCase _syncUserDataUseCase;

  /// 디바운스 자동 백업 대기 시간.
  final Duration debounceDuration;

  /// 백그라운드 동기화가 성공적으로 완료되었을 때 호출되는 선택적 콜백.
  final void Function(SyncSummary summary)? onSyncCompleted;

  bool _isSyncing = false;
  bool _isDisposed = false;
  Timer? _debounceTimer;

  /// 현재 백그라운드 자동 동기화가 실행 중인지 여부.
  bool get isSyncing => _isSyncing;

  /// 예약된 디바운스 자동 백업 타이머를 취소합니다.
  ///
  /// 수동 동기화·로그아웃·계정 탈퇴 직전에 호출해 중복 실행을 방지합니다.
  void cancelScheduledBackup() {
    _debounceTimer?.cancel();
    _debounceTimer = null;
  }

  /// 로컬 학습 데이터 변경 후 [debounceDuration] 뒤에 자동 백업을 예약합니다.
  ///
  /// 비로그인 상태이거나 이미 폐기된 경우에는 타이머를 등록하지 않습니다.
  void scheduleDebouncedBackup() {
    if (_isDisposed || _authService.currentUser == null) {
      return;
    }
    _debounceTimer?.cancel();
    _debounceTimer = Timer(debounceDuration, () {
      _debounceTimer = null;
      unawaited(syncIfPending());
    });
  }

  /// 앱 시작 시 로그인·온라인 상태라면 1회 Pull-First 양방향 동기화를 실행합니다.
  ///
  /// 다른 기기에서 먼저 저장한 원격 기록을 내려받아야 하므로 로컬 `isDirty` 여부와 무관하게 실행합니다.
  Future<SyncSummary?> syncOnAppStart() {
    return _runSync(requirePendingLocalChanges: false);
  }

  /// 로컬 DB에 미동기화 변경(`isDirty`)이 있을 때만 즉시 1회 클라우드 동기화를 실행합니다.
  ///
  /// 변경 사항이 없으면 Firestore 네트워크 호출 없이 즉시 `null`을 반환합니다.
  Future<SyncSummary?> syncIfPending() {
    cancelScheduledBackup();
    return _runSync(requirePendingLocalChanges: true);
  }

  /// 예약된 타이머를 정리하고 이후 자동 동기화 요청을 차단합니다.
  void dispose() {
    _isDisposed = true;
    cancelScheduledBackup();
  }

  Future<SyncSummary?> _runSync({
    required bool requirePendingLocalChanges,
  }) async {
    if (_isDisposed || _isSyncing) {
      return null;
    }

    final activeUser = _authService.currentUser;
    if (activeUser == null) {
      return null;
    }

    _isSyncing = true;
    try {
      final isOnline = await _networkStatusService.checkIsOnline();
      if (_isDisposed || !isOnline) {
        return null;
      }

      if (requirePendingLocalChanges) {
        final pendingResult = await _syncUserDataUseCase
            .hasPendingLocalChanges();
        final hasPending = switch (pendingResult) {
          Ok(:final value) => value,
          Error() => false,
        };
        if (_isDisposed || !hasPending) {
          return null;
        }
      }

      final syncResult = await _syncUserDataUseCase.execute(
        userId: activeUser.userId,
      );
      switch (syncResult) {
        case Ok(:final value):
          if (!_isDisposed) {
            onSyncCompleted?.call(value);
          }
          return value;
        case Error():
          // 백그라운드 자동 동기화 실패는 학습 화면을 방해하지 않고 다음 기회에 재시도합니다.
          return null;
      }
    } on Exception {
      return null;
    } finally {
      _isSyncing = false;
    }
  }
}
