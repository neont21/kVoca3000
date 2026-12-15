import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 사용자별 FSRS-5 단어 학습 진도 및 동기화 상태를 관리하는 Repository 인터페이스입니다.
abstract interface class StudyProgressRepository {
  /// 특정 단어 [wordId]의 학습 진도를 조회합니다. 미학습 단어이면 `null`을 반환합니다.
  Future<Result<StudyProgress?>> getProgressByWordId(String wordId);

  /// 기준 시각 [asOf] 이전에 복습 기한(`dueAt`)이 도래한 카드 목록을 조회합니다.
  Future<Result<List<StudyProgress>>> getDueProgress({
    required DateTime asOf,
    int limit = 100,
  });

  /// 저장된 전체 학습 진도를 `wordId -> StudyProgress` 맵으로 조회합니다.
  Future<Result<Map<String, StudyProgress>>> getAllProgressMap();

  /// 학습 진도 변경 사항을 `wordId -> StudyProgress` 맵 스트림으로 관찰합니다.
  Stream<Map<String, StudyProgress>> watchAllProgressMap();

  /// 단어 학습 진도 [progress]를 로컬 DB에 저장(`UPSERT`)합니다.
  Future<Result<void>> saveProgress(StudyProgress progress);

  /// 여러 단어 학습 진도 [progressList]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<Result<void>> saveProgressBatch(List<StudyProgress> progressList);

  /// 클라우드 미동기화(`isDirty == true`) 레코드 목록을 조회합니다.
  Future<Result<List<StudyProgress>>> getDirtyProgress();

  /// 동기화 완료된 단어 진도의 `isDirty` 플래그를 낙관적 동시성 조건(`updatedAt <= 기준 시각`)으로 해제합니다.
  Future<Result<void>> markAsSynced(
    Map<String, DateTime> syncedUpdatedAtByWordId,
  );

  /// 로컬 DB의 모든 단어 학습 진도를 초기화합니다(로그아웃·계정 탈퇴용).
  Future<Result<void>> clearAllProgress();
}
