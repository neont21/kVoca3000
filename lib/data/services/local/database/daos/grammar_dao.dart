import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_attempts_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_sentences_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/sentence_word_links_table.dart';

part 'grammar_dao.g.dart';

/// 구문 문장([GrammarSentences]), 단어 조인([SentenceWordLinks]) 및
/// 풀이 기록([GrammarAttempts]) 테이블의 SQL/Drift 쿼리를 담당하는 DAO입니다.
@DriftAccessor(
  tables: <Type>[GrammarSentences, SentenceWordLinks, GrammarAttempts],
)
class GrammarDao extends DatabaseAccessor<AppDatabase> with _$GrammarDaoMixin {
  /// [attachedDatabase]에 연결된 [GrammarDao]를 생성합니다.
  GrammarDao(super.attachedDatabase);

  /// 고유 식별자 [sentenceId]에 해당하는 단건 구문을 조회합니다.
  Future<GrammarSentence?> selectSentenceById(String sentenceId) {
    return (select(grammarSentences)
          ..where((sentence) => sentence.id.equals(sentenceId)))
        .getSingleOrNull();
  }

  /// 지정된 카테고리 목록 [categoryNames]에 속하는 구문을 ID 오름차순으로 조회합니다.
  ///
  /// [categoryNames]가 비어 있으면 전체 구문을 조회합니다.
  Future<List<GrammarSentence>> selectSentencesByCategories(
    List<String> categoryNames,
  ) {
    final query = select(grammarSentences);
    if (categoryNames.isNotEmpty) {
      query.where((sentence) => sentence.grammarCategory.isIn(categoryNames));
    }
    query.orderBy([(sentence) => OrderingTerm.asc(sentence.id)]);
    return query.get();
  }

  /// 지정된 [wordIds] 중 하나 이상에 연결된 구문 목록을 조인 조회합니다.
  Future<List<GrammarSentence>> selectSentencesLinkedToWords({
    required List<String> wordIds,
    List<String> categoryNames = const <String>[],
  }) async {
    final matchedLinks = await (select(
      sentenceWordLinks,
    )..where((link) => link.wordId.isIn(wordIds))).get();

    final matchedSentenceIds = matchedLinks
        .map((link) => link.sentenceId)
        .toSet()
        .toList(growable: false);
    if (matchedSentenceIds.isEmpty) {
      return const <GrammarSentence>[];
    }

    final query = select(grammarSentences)
      ..where((sentence) => sentence.id.isIn(matchedSentenceIds));
    if (categoryNames.isNotEmpty) {
      query.where((sentence) => sentence.grammarCategory.isIn(categoryNames));
    }
    return query.get();
  }

  /// 여러 문장 [sentenceIds]에 연결된 단어 링크 목록을 조회합니다.
  Future<List<SentenceWordLink>> selectWordLinksForSentences(
    List<String> sentenceIds,
  ) {
    return (select(
      sentenceWordLinks,
    )..where((link) => link.sentenceId.isIn(sentenceIds))).get();
  }

  /// Track 2 풀이 기록 [companion]을 저장(`UPSERT`)합니다.
  Future<void> upsertAttempt(GrammarAttemptsCompanion companion) async {
    await into(grammarAttempts).insertOnConflictUpdate(companion);
  }

  /// 여러 Track 2 풀이 기록 [companions]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  ///
  /// 클라우드 동기화 시 다수 풀이 기록을 한 번에 반영해 I/O 오버헤드를 최소화합니다.
  Future<void> upsertAttemptsBatch(
    List<GrammarAttemptsCompanion> companions,
  ) async {
    if (companions.isEmpty) {
      return;
    }
    await batch((batchExecutor) {
      batchExecutor.insertAllOnConflictUpdate(grammarAttempts, companions);
    });
  }

  /// 저장된 모든 Track 2 풀이 기록을 조회합니다.
  Future<List<GrammarAttempt>> selectAllAttempts() {
    return select(grammarAttempts).get();
  }

  /// 클라우드 미동기화(`isDirty == true`) Track 2 풀이 기록을 조회합니다.
  Future<List<GrammarAttempt>> selectDirtyAttempts() {
    return (select(
      grammarAttempts,
    )..where((attempt) => attempt.isDirty.equals(true))).get();
  }

  /// 동기화 완료된 구문 풀이 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  ///
  /// 원격 Push 도중 로컬에서 다시 수정된 레코드(`updatedAt > pushedUpdatedAt`)는
  /// `isDirty = true`를 유지해 다음 동기화에서 누락되지 않도록 보호합니다.
  Future<void> clearAttemptsDirtyFlags(
    Map<String, DateTime> syncedUpdatedAtBySentenceId,
  ) async {
    if (syncedUpdatedAtBySentenceId.isEmpty) {
      return;
    }
    await transaction(() async {
      for (final entry in syncedUpdatedAtBySentenceId.entries) {
        await (update(grammarAttempts)..where(
              (attempt) =>
                  attempt.sentenceId.equals(entry.key) &
                  attempt.updatedAt.isSmallerOrEqualValue(entry.value.toUtc()),
            ))
            .write(const GrammarAttemptsCompanion(isDirty: Value(false)));
      }
    });
  }

  /// 로컬에 저장된 모든 Track 2 구문 풀이 기록을 삭제합니다(정적 문장 데이터는 유지).
  Future<void> deleteAllAttempts() async {
    await delete(grammarAttempts).go();
  }
}
