import 'package:drift/drift.dart';

/// 사용자별 마지막 클라우드 동기화 완료 시각(워터마크)을 저장하는 로컬 전용 테이블입니다.
///
/// 2회차 이후 동기화에서 변경된 문서만 조회하는 증분 Pull(Delta Sync)에 사용되며,
/// 로그아웃 또는 계정 탈퇴 시 초기화되어 다음 로그인에서 전체 Pull이 보장됩니다.
@DataClassName('SyncCheckpointRow')
class SyncCheckpoints extends Table {
  /// Firebase Authentication 사용자 식별자 (`uid`).
  TextColumn get userId => text()();

  /// 마지막으로 성공 완료된 동기화 시작 기준 시각 (UTC).
  DateTimeColumn get lastSyncedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {userId};
}
