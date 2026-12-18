import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';

/// 계정 로그인 및 클라우드 동기화 시트가 렌더링하는 불변 상태 스냅샷입니다.
@immutable
final class AccountSyncUiState {
  /// [AccountSyncUiState] 인스턴스를 생성합니다.
  const AccountSyncUiState({
    required this.user,
    this.isBusy = false,
    this.lastSyncSummary,
    this.statusMessage,
    this.errorMessage,
    this.canForceSignOut = false,
  });

  /// 현재 로그인된 사용자 정보. 비로그인 상태이면 `null`입니다.
  final AuthUser? user;

  /// 로그인·동기화·로그아웃·탈퇴 작업이 진행 중인지 여부.
  final bool isBusy;

  /// 가장 최근 완료된 클라우드 동기화 요약.
  final SyncSummary? lastSyncSummary;

  /// 사용자에게 안내할 최신 성공/상태 메시지.
  final String? statusMessage;

  /// 사용자에게 안내할 최신 오류 메시지.
  final String? errorMessage;

  /// 미동기화 기록이 남은 상태에서 로그아웃 전 동기화가 실패해 강제 로그아웃 탈출구를 노출할지 여부.
  final bool canForceSignOut;

  /// 현재 로그인되어 있는지 여부.
  bool get isSignedIn => user != null;

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  AccountSyncUiState copyWith({
    AuthUser? user,
    bool clearUser = false,
    bool? isBusy,
    SyncSummary? lastSyncSummary,
    bool clearLastSyncSummary = false,
    String? statusMessage,
    bool clearStatusMessage = false,
    String? errorMessage,
    bool clearErrorMessage = false,
    bool? canForceSignOut,
  }) {
    return AccountSyncUiState(
      user: clearUser ? null : (user ?? this.user),
      isBusy: isBusy ?? this.isBusy,
      lastSyncSummary: clearLastSyncSummary
          ? null
          : (lastSyncSummary ?? this.lastSyncSummary),
      statusMessage: clearStatusMessage
          ? null
          : (statusMessage ?? this.statusMessage),
      errorMessage: clearErrorMessage
          ? null
          : (errorMessage ?? this.errorMessage),
      canForceSignOut: canForceSignOut ?? this.canForceSignOut,
    );
  }
}
