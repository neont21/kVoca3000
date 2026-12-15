import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/user_activity_dao.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// [UserActivityDao]를 감싸 Drift 타입과 [UserPreferences]/[DailyStudyLog] 도메인 모델 간
/// 변환 및 예외 정규화를 전담하는 로컬 서비스입니다.
final class UserActivityLocalService {
  /// [userActivityDao]를 주입받아 [UserActivityLocalService]를 생성합니다.
  const UserActivityLocalService({required this._userActivityDao});

  final UserActivityDao _userActivityDao;

  /// 저장된 사용자 학습 옵션을 조회합니다. 저장 이력이 없으면 `null`을 반환합니다.
  Future<UserPreferences?> fetchPreferences() {
    return _guardDatabase('fetchPreferences', () async {
      final row = await _userActivityDao.selectPreferences();
      return row == null ? null : _mapPreferencesRow(row);
    });
  }

  /// 사용자 학습 옵션 [preferences]를 로컬 DB에 저장(`UPSERT`)합니다.
  Future<void> savePreferences(UserPreferences preferences) {
    return _guardDatabase('savePreferences', () async {
      final levelsJson = jsonEncode(
        preferences.selectedWordLevels
            .map((level) => level.name)
            .toList(growable: false),
      );
      final categoriesJson = jsonEncode(
        preferences.selectedGrammarCategories
            .map((category) => category.name)
            .toList(growable: false),
      );
      await _userActivityDao.upsertPreferences(
        db.UserPreferencesRecordsCompanion(
          id: const Value(UserActivityDao.defaultPreferencesId),
          selectedWordLevelsJson: Value(levelsJson),
          hideMasteredWords: Value(preferences.hideMasteredWords),
          selectedGrammarCategoriesJson: Value(categoriesJson),
          updatedAt: Value(preferences.updatedAt.toUtc()),
          isDirty: Value(preferences.isDirty),
        ),
      );
    });
  }

  /// 동기화 완료된 사용자 학습 옵션의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<void> markPreferencesAsSynced({
    required DateTime ifUpdatedAtOrBefore,
  }) {
    return _guardDatabase('markPreferencesAsSynced', () async {
      await _userActivityDao.clearPreferencesDirtyFlag(
        ifUpdatedAtOrBefore: ifUpdatedAtOrBefore,
      );
    });
  }

  /// 기준 일자([minDateKey]) 이후의 일별 학습 기록을 `dateKey -> DailyStudyLog` 맵으로 조회합니다.
  Future<Map<String, DailyStudyLog>> fetchDailyLogsSince(String minDateKey) {
    return _guardDatabase('fetchDailyLogsSince', () async {
      final rows = await _userActivityDao.selectDailyLogsSince(minDateKey);
      return Map<String, DailyStudyLog>.unmodifiable(<String, DailyStudyLog>{
        for (final row in rows) row.dateKey: _mapDailyLogRow(row),
      });
    });
  }

  /// 기준 일자([minDateKey]) 이후의 일별 학습 기록을 실시간 스트림으로 관찰합니다.
  Stream<Map<String, DailyStudyLog>> watchDailyLogsSince(String minDateKey) {
    return _userActivityDao.watchDailyLogsSince(minDateKey).map(
      (rows) => Map<String, DailyStudyLog>.unmodifiable(<String, DailyStudyLog>{
        for (final row in rows) row.dateKey: _mapDailyLogRow(row),
      }),
    );
  }

  /// 특정 날짜([dateKey])의 단어·구문 학습 횟수를 원자적으로 누적합니다.
  Future<void> recordStudyActivity({
    required String dateKey,
    int vocabDelta = 0,
    int grammarDelta = 0,
    required DateTime updatedAt,
  }) {
    return _guardDatabase('recordStudyActivity', () async {
      await _userActivityDao.incrementDailyLog(
        dateKey: dateKey,
        vocabDelta: vocabDelta,
        grammarDelta: grammarDelta,
        updatedAt: updatedAt,
      );
    });
  }

  /// 클라우드 미동기화(`isDirty == true`) 일별 학습 기록을 조회합니다.
  Future<List<DailyStudyLog>> fetchDirtyDailyLogs() {
    return _guardDatabase('fetchDirtyDailyLogs', () async {
      final rows = await _userActivityDao.selectDirtyDailyLogs();
      return rows.map(_mapDailyLogRow).toList(growable: false);
    });
  }

  /// 동기화 완료된 일별 학습 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<void> markDailyLogsAsSynced(
    Map<String, DateTime> syncedUpdatedAtByDateKey,
  ) {
    return _guardDatabase('markDailyLogsAsSynced', () async {
      if (syncedUpdatedAtByDateKey.isEmpty) {
        return;
      }
      await _userActivityDao.clearDailyLogsDirtyFlags(syncedUpdatedAtByDateKey);
    });
  }

  /// 클라우드에서 내려받은 일별 학습 기록([log])을 로컬 DB에 UPSERT합니다.
  Future<void> saveDailyLog(DailyStudyLog log) {
    return _guardDatabase('saveDailyLog', () async {
      await _userActivityDao.upsertDailyLog(_mapDailyLogToCompanion(log));
    });
  }

  /// 여러 일별 학습 기록([logs])을 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<void> saveDailyLogsBatch(List<DailyStudyLog> logs) {
    return _guardDatabase('saveDailyLogsBatch', () async {
      if (logs.isEmpty) {
        return;
      }
      final companions = logs
          .map(_mapDailyLogToCompanion)
          .toList(growable: false);
      await _userActivityDao.upsertDailyLogsBatch(companions);
    });
  }

  db.DailyStudyLogsCompanion _mapDailyLogToCompanion(DailyStudyLog log) {
    return db.DailyStudyLogsCompanion(
      dateKey: Value(log.dateKey),
      vocabCount: Value(log.vocabCount),
      grammarCount: Value(log.grammarCount),
      updatedAt: Value(log.updatedAt.toUtc()),
      isDirty: Value(log.isDirty),
    );
  }

  /// 특정 사용자([userId])의 마지막 클라우드 동기화 완료 시각(UTC)을 조회합니다.
  ///
  /// 최초 로그인 등 동기화 이력이 없으면 `null`을 반환합니다.
  Future<DateTime?> fetchLastSyncedAt(String userId) {
    return _guardDatabase('fetchLastSyncedAt', () async {
      final row = await _userActivityDao.selectSyncCheckpoint(userId);
      return row?.lastSyncedAt.toUtc();
    });
  }

  /// 특정 사용자([userId])의 마지막 클라우드 동기화 완료 시각([syncedAt])을 저장합니다.
  Future<void> saveLastSyncedAt({
    required String userId,
    required DateTime syncedAt,
  }) {
    return _guardDatabase('saveLastSyncedAt', () async {
      await _userActivityDao.upsertSyncCheckpoint(
        userId: userId,
        syncedAt: syncedAt,
      );
    });
  }

  /// 로컬 DB의 사용자 학습 옵션, 일별 학습 기록 및 동기화 워터마크를 모두 초기화합니다.
  Future<void> clearAllActivity() {
    return _guardDatabase('clearAllActivity', () async {
      await _userActivityDao.deleteAllActivity();
    });
  }

  Future<T> _guardDatabase<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw LocalDatabaseException(operation: operation, cause: error);
    }
  }

  UserPreferences _mapPreferencesRow(db.UserPreferencesRecord row) {
    final decodedLevels = (jsonDecode(row.selectedWordLevelsJson) as List<dynamic>)
        .map((item) => WordLevel.values.byName(item as String))
        .toList(growable: false);
    final decodedCategories =
        (jsonDecode(row.selectedGrammarCategoriesJson) as List<dynamic>)
            .map((item) => GrammarCategory.values.byName(item as String))
            .toList(growable: false);

    return UserPreferences(
      selectedWordLevels: List<WordLevel>.unmodifiable(
        decodedLevels.isEmpty ? WordLevel.values : decodedLevels,
      ),
      hideMasteredWords: row.hideMasteredWords,
      selectedGrammarCategories: List<GrammarCategory>.unmodifiable(
        decodedCategories.isEmpty ? GrammarCategory.values : decodedCategories,
      ),
      updatedAt: row.updatedAt,
      isDirty: row.isDirty,
    );
  }

  DailyStudyLog _mapDailyLogRow(db.DailyStudyLogRow row) {
    return DailyStudyLog(
      dateKey: row.dateKey,
      vocabCount: row.vocabCount,
      grammarCount: row.grammarCount,
      updatedAt: row.updatedAt,
      isDirty: row.isDirty,
    );
  }
}
