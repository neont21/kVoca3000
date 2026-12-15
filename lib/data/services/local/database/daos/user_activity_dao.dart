import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/daily_study_logs_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/sync_checkpoints_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/user_preferences_records_table.dart';

part 'user_activity_dao.g.dart';

/// 사용자 학습 옵션([UserPreferencesRecords]), 일별 학습 기록([DailyStudyLogs]) 및
/// 증분 동기화 워터마크([SyncCheckpoints])를 관리하는 Drift DAO입니다.
@DriftAccessor(
  tables: <Type>[UserPreferencesRecords, DailyStudyLogs, SyncCheckpoints],
)
class UserActivityDao extends DatabaseAccessor<AppDatabase>
    with _$UserActivityDaoMixin {
  /// [attachedDatabase]에 연결된 [UserActivityDao]를 생성합니다.
  UserActivityDao(super.attachedDatabase);

  /// 고정 단일 설정 레코드 ID.
  static const String defaultPreferencesId = 'default';

  /// 저장된 사용자 학습 옵션 레코드를 조회합니다.
  Future<UserPreferencesRecord?> selectPreferences() {
    return (select(userPreferencesRecords)
          ..where((table) => table.id.equals(defaultPreferencesId)))
        .getSingleOrNull();
  }

  /// 사용자 학습 옵션을 UPSERT합니다.
  Future<void> upsertPreferences(UserPreferencesRecordsCompanion entry) {
    return into(userPreferencesRecords).insertOnConflictUpdate(entry);
  }

  /// 동기화 완료된 사용자 학습 옵션의 `isDirty`를 낙관적 동시성 조건으로 해제합니다.
  ///
  /// Push 도중 사용자가 옵션을 다시 변경한 경우(`updatedAt > ifUpdatedAtOrBefore`)에는
  /// `isDirty = true`를 유지해 최신 변경분이 덮어씌워지지 않도록 보호합니다.
  Future<void> clearPreferencesDirtyFlag({
    required DateTime ifUpdatedAtOrBefore,
  }) {
    return (update(userPreferencesRecords)..where(
          (table) =>
              table.id.equals(defaultPreferencesId) &
              table.updatedAt.isSmallerOrEqualValue(
                ifUpdatedAtOrBefore.toUtc(),
              ),
        ))
        .write(const UserPreferencesRecordsCompanion(isDirty: Value(false)));
  }

  /// 기준 날짜 키([minDateKey]) 이후의 일별 학습 기록을 날짜 오름차순으로 조회합니다.
  Future<List<DailyStudyLogRow>> selectDailyLogsSince(String minDateKey) {
    return (select(dailyStudyLogs)
          ..where((table) => table.dateKey.isBiggerOrEqualValue(minDateKey))
          ..orderBy(<OrderingTerm Function(DailyStudyLogs)>[
            (table) => OrderingTerm.asc(table.dateKey),
          ]))
        .get();
  }

  /// 기준 날짜 키([minDateKey]) 이후의 일별 학습 기록 변경을 실시간 스트림으로 관찰합니다.
  Stream<List<DailyStudyLogRow>> watchDailyLogsSince(String minDateKey) {
    return (select(dailyStudyLogs)
          ..where((table) => table.dateKey.isBiggerOrEqualValue(minDateKey))
          ..orderBy(<OrderingTerm Function(DailyStudyLogs)>[
            (table) => OrderingTerm.asc(table.dateKey),
          ]))
        .watch();
  }

  /// 특정 날짜([dateKey])의 단어·구문 학습 횟수를 원자적 트랜잭션으로 누적합니다.
  Future<void> incrementDailyLog({
    required String dateKey,
    required int vocabDelta,
    required int grammarDelta,
    required DateTime updatedAt,
  }) {
    return transaction(() async {
      final existing = await (select(
        dailyStudyLogs,
      )..where((table) => table.dateKey.equals(dateKey))).getSingleOrNull();

      final nextVocabCount = (existing?.vocabCount ?? 0) + vocabDelta;
      final nextGrammarCount = (existing?.grammarCount ?? 0) + grammarDelta;

      await into(dailyStudyLogs).insertOnConflictUpdate(
        DailyStudyLogsCompanion(
          dateKey: Value(dateKey),
          vocabCount: Value(nextVocabCount),
          grammarCount: Value(nextGrammarCount),
          updatedAt: Value(updatedAt.toUtc()),
          isDirty: const Value(true),
        ),
      );
    });
  }

  /// 일별 학습 기록을 UPSERT합니다 (클라우드 동기화 병합용).
  Future<void> upsertDailyLog(DailyStudyLogsCompanion entry) {
    return into(dailyStudyLogs).insertOnConflictUpdate(entry);
  }

  /// 여러 일별 학습 기록 [entries]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  ///
  /// 클라우드 동기화 병합 시 날짜별 기록을 한 번에 커밋하여 쓰기 지연을 줄입니다.
  Future<void> upsertDailyLogsBatch(
    List<DailyStudyLogsCompanion> entries,
  ) async {
    if (entries.isEmpty) {
      return;
    }
    await batch((batchExecutor) {
      batchExecutor.insertAllOnConflictUpdate(dailyStudyLogs, entries);
    });
  }

  /// 클라우드 미동기화(`isDirty == true`) 일별 학습 기록 목록을 조회합니다.
  Future<List<DailyStudyLogRow>> selectDirtyDailyLogs() {
    return (select(
      dailyStudyLogs,
    )..where((table) => table.isDirty.equals(true))).get();
  }

  /// 동기화 완료된 일별 학습 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<void> clearDailyLogsDirtyFlags(
    Map<String, DateTime> syncedUpdatedAtByDateKey,
  ) async {
    if (syncedUpdatedAtByDateKey.isEmpty) {
      return;
    }
    await transaction(() async {
      for (final entry in syncedUpdatedAtByDateKey.entries) {
        await (update(dailyStudyLogs)..where(
              (table) =>
                  table.dateKey.equals(entry.key) &
                  table.updatedAt.isSmallerOrEqualValue(entry.value.toUtc()),
            ))
            .write(const DailyStudyLogsCompanion(isDirty: Value(false)));
      }
    });
  }

  /// 특정 사용자([userId])의 마지막 동기화 완료 시각(워터마크)을 조회합니다.
  Future<SyncCheckpointRow?> selectSyncCheckpoint(String userId) {
    return (select(
      syncCheckpoints,
    )..where((table) => table.userId.equals(userId))).getSingleOrNull();
  }

  /// 특정 사용자([userId])의 마지막 동기화 완료 시각([syncedAt])을 저장(`UPSERT`)합니다.
  Future<void> upsertSyncCheckpoint({
    required String userId,
    required DateTime syncedAt,
  }) {
    return into(syncCheckpoints).insertOnConflictUpdate(
      SyncCheckpointsCompanion(
        userId: Value(userId),
        lastSyncedAt: Value(syncedAt.toUtc()),
      ),
    );
  }

  /// 로컬에 저장된 사용자 학습 옵션, 일별 학습 기록 및 동기화 워터마크를 트랜잭션으로 모두 삭제합니다.
  Future<void> deleteAllActivity() {
    return transaction(() async {
      await delete(userPreferencesRecords).go();
      await delete(dailyStudyLogs).go();
      await delete(syncCheckpoints).go();
    });
  }
}
