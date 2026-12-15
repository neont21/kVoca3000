import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository.dart';
import 'package:k_voca_3000/data/services/local/user_activity_local_service.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [UserActivityLocalService]를 통해 사용자 학습 옵션과 일별 학습 잔디 기록을
/// 영속화하는 오프라인 우선 [UserActivityRepository] 구현체입니다.
final class UserActivityRepositoryLocal implements UserActivityRepository {
  /// [localService]를 주입받아 [UserActivityRepositoryLocal]을 생성합니다.
  const UserActivityRepositoryLocal({required this._localService});

  final UserActivityLocalService _localService;

  @override
  Future<Result<UserPreferences>> getPreferences() async {
    try {
      final stored = await _localService.fetchPreferences();
      return Result.ok(stored ?? UserPreferences.defaults(now: DateTime.now()));
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> savePreferences(UserPreferences preferences) async {
    try {
      await _localService.savePreferences(preferences);
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> markPreferencesAsSynced({
    required DateTime ifUpdatedAtOrBefore,
  }) async {
    try {
      await _localService.markPreferencesAsSynced(
        ifUpdatedAtOrBefore: ifUpdatedAtOrBefore,
      );
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Map<String, DailyStudyLog>>> getDailyLogsSince(
    String minDateKey,
  ) async {
    try {
      final logs = await _localService.fetchDailyLogsSince(minDateKey);
      return Result.ok(logs);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Stream<Map<String, DailyStudyLog>> watchDailyLogsSince(String minDateKey) {
    return _localService.watchDailyLogsSince(minDateKey);
  }

  @override
  Future<Result<void>> recordStudyActivity({
    required DateTime studiedAt,
    int vocabDelta = 0,
    int grammarDelta = 0,
  }) async {
    try {
      final localTime = studiedAt.toLocal();
      final dateKey = DailyStudyLog.formatDateKey(localTime);
      await _localService.recordStudyActivity(
        dateKey: dateKey,
        vocabDelta: vocabDelta,
        grammarDelta: grammarDelta,
        updatedAt: studiedAt.toUtc(),
      );
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<DailyStudyLog>>> getDirtyDailyLogs() async {
    try {
      final dirty = await _localService.fetchDirtyDailyLogs();
      return Result.ok(dirty);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> markDailyLogsAsSynced(
    Map<String, DateTime> syncedUpdatedAtByDateKey,
  ) async {
    try {
      await _localService.markDailyLogsAsSynced(syncedUpdatedAtByDateKey);
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveDailyLog(DailyStudyLog log) async {
    try {
      await _localService.saveDailyLog(log);
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveDailyLogsBatch(List<DailyStudyLog> logs) async {
    try {
      await _localService.saveDailyLogsBatch(logs);
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<DateTime?>> getLastSyncedAt(String userId) async {
    try {
      final lastSyncedAt = await _localService.fetchLastSyncedAt(userId);
      return Result.ok(lastSyncedAt);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveLastSyncedAt({
    required String userId,
    required DateTime syncedAt,
  }) async {
    try {
      await _localService.saveLastSyncedAt(userId: userId, syncedAt: syncedAt);
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> clearAllActivity() async {
    try {
      await _localService.clearAllActivity();
      return const Result.ok(null);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
