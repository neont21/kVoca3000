import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

/// Track 1 예문 및 Track 2 구문·문법 문장과 풀이 기록을 관리하는 Repository 인터페이스입니다.
abstract interface class GrammarRepository {
  /// 고유 식별자 [sentenceId]에 해당하는 단건 문장을 조회합니다.
  Future<Result<GrammarSentence?>> getSentenceById(String sentenceId);

  /// 지정된 [categories]에 속하는 구문 목록을 조회합니다.
  ///
  /// [categories]가 비어 있으면 전체 구문 목록을 반환합니다.
  Future<Result<List<GrammarSentence>>> getSentencesByCategories(
    Set<GrammarCategory> categories,
  );

  /// 특정 [wordIds] 중 하나 이상이 포함된 문장 목록을 조인 조회합니다.
  Future<Result<List<GrammarSentence>>> getSentencesLinkedToWords({
    required Set<String> wordIds,
    Set<GrammarCategory> categories = const <GrammarCategory>{},
  });

  /// Track 2 구문 풀이 결과 [attempt]를 저장(`UPSERT`)합니다.
  Future<Result<void>> saveAttempt(GrammarAttempt attempt);

  /// 여러 Track 2 구문 풀이 결과 [attempts]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<Result<void>> saveAttemptsBatch(List<GrammarAttempt> attempts);

  /// 저장된 모든 Track 2 풀이 기록을 문장 ID 기준 맵으로 조회합니다.
  Future<Result<Map<String, GrammarAttempt>>> getAllAttemptsBySentenceId();

  /// 클라우드 미동기화(`isDirty == true`) Track 2 풀이 기록을 조회합니다.
  Future<Result<List<GrammarAttempt>>> getDirtyAttempts();

  /// 동기화 완료된 Track 2 풀이 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<Result<void>> markAttemptsAsSynced(
    Map<String, DateTime> syncedUpdatedAtBySentenceId,
  );

  /// 로컬 DB의 모든 Track 2 구문 풀이 기록을 초기화합니다(정적 문장은 유지).
  Future<Result<void>> clearAllAttempts();
}
