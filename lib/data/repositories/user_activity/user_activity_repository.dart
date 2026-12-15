import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 사용자 학습 옵션([UserPreferences]) 및 일별 학습 잔디 기록([DailyStudyLog])에 대한
/// Repository 계약 인터페이스입니다.
abstract interface class UserActivityRepository {
  /// 저장된 사용자 학습 옵션을 조회합니다. 저장 이력이 없으면 기본값을 반환합니다.
  Future<Result<UserPreferences>> getPreferences();

  /// 사용자 학습 옵션 [preferences]를 영구 저장합니다.
  Future<Result<void>> savePreferences(UserPreferences preferences);

  /// 동기화 완료된 사용자 학습 옵션의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<Result<void>> markPreferencesAsSynced({
    required DateTime ifUpdatedAtOrBefore,
  });

  /// 기준 일자([minDateKey]) 이후의 일별 학습 기록 맵을 조회합니다.
  Future<Result<Map<String, DailyStudyLog>>> getDailyLogsSince(
    String minDateKey,
  );

  /// 기준 일자([minDateKey]) 이후의 일별 학습 기록 변경을 실시간 스트림으로 관찰합니다.
  Stream<Map<String, DailyStudyLog>> watchDailyLogsSince(String minDateKey);

  /// 오늘 날짜 기준 단어·구문 학습 횟수를 누적 기록합니다.
  Future<Result<void>> recordStudyActivity({
    required DateTime studiedAt,
    int vocabDelta = 0,
    int grammarDelta = 0,
  });

  /// 클라우드 미동기화(`isDirty == true`) 일별 학습 기록을 조회합니다.
  Future<Result<List<DailyStudyLog>>> getDirtyDailyLogs();

  /// 동기화 완료된 일별 학습 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<Result<void>> markDailyLogsAsSynced(
    Map<String, DateTime> syncedUpdatedAtByDateKey,
  );

  /// 클라우드 병합용 일별 학습 기록([log])을 로컬 DB에 저장(`UPSERT`)합니다.
  Future<Result<void>> saveDailyLog(DailyStudyLog log);

  /// 여러 일별 학습 기록([logs])을 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<Result<void>> saveDailyLogsBatch(List<DailyStudyLog> logs);

  /// 특정 사용자([userId])의 마지막 클라우드 동기화 완료 시각(UTC)을 조회합니다.
  ///
  /// 최초 동기화 전이거나 로그아웃 직후에는 `null`을 반환합니다.
  Future<Result<DateTime?>> getLastSyncedAt(String userId);

  /// 특정 사용자([userId])의 마지막 클라우드 동기화 완료 시각([syncedAt])을 영구 저장합니다.
  Future<Result<void>> saveLastSyncedAt({
    required String userId,
    required DateTime syncedAt,
  });

  /// 로컬 DB의 사용자 학습 옵션, 일별 학습 기록 및 동기화 워터마크를 모두 초기화합니다.
  Future<Result<void>> clearAllActivity();
}
