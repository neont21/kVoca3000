import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/grammar_dao.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// [GrammarDao]를 감싸 Drift 타입과 [GrammarSentence]/[GrammarAttempt] 간 변환 및
/// 예외 정규화를 전담하는 로컬 서비스입니다.
final class GrammarLocalService {
  /// [grammarDao]를 주입받아 [GrammarLocalService]를 생성합니다.
  const GrammarLocalService({required this._grammarDao});

  final GrammarDao _grammarDao;

  /// 고유 식별자 [sentenceId]에 해당하는 단건 문장을 조회합니다.
  Future<GrammarSentence?> fetchSentenceById(String sentenceId) {
    return _guardDatabase('fetchSentenceById', () async {
      final row = await _grammarDao.selectSentenceById(sentenceId);
      if (row == null) {
        return null;
      }
      final linksMap = await _fetchWordLinksMap(<String>[row.id]);
      return _mapRowToDomain(row, linksMap[row.id] ?? const <String>[]);
    });
  }

  /// 지정된 [categories]에 속하는 구문 목록을 조회합니다.
  Future<List<GrammarSentence>> fetchSentencesByCategories(
    Set<GrammarCategory> categories,
  ) {
    return _guardDatabase('fetchSentencesByCategories', () async {
      final categoryNames =
          categories.map((category) => category.name).toList();
      final rows = await _grammarDao.selectSentencesByCategories(categoryNames);
      final linksMap = await _fetchWordLinksMap(rows.map((row) => row.id));
      return rows
          .map(
            (row) => _mapRowToDomain(row, linksMap[row.id] ?? const <String>[]),
          )
          .toList(growable: false);
    });
  }

  /// 특정 [wordIds] 중 하나 이상이 포함된 문장 목록을 조회합니다.
  Future<List<GrammarSentence>> fetchSentencesLinkedToWords({
    required Set<String> wordIds,
    Set<GrammarCategory> categories = const <GrammarCategory>{},
  }) {
    return _guardDatabase('fetchSentencesLinkedToWords', () async {
      if (wordIds.isEmpty) {
        return const <GrammarSentence>[];
      }
      final categoryNames =
          categories.map((category) => category.name).toList();
      final rows = await _grammarDao.selectSentencesLinkedToWords(
        wordIds: wordIds.toList(growable: false),
        categoryNames: categoryNames,
      );
      final linksMap = await _fetchWordLinksMap(rows.map((row) => row.id));
      return rows
          .map(
            (row) => _mapRowToDomain(row, linksMap[row.id] ?? const <String>[]),
          )
          .toList(growable: false);
    });
  }

  /// Track 2 구문 풀이 기록 [attempt]를 저장(`UPSERT`)합니다.
  Future<void> saveAttempt(GrammarAttempt attempt) {
    return _guardDatabase('saveAttempt', () async {
      await _grammarDao.upsertAttempt(_mapAttemptToCompanion(attempt));
    });
  }

  /// 여러 Track 2 구문 풀이 기록 [attempts]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<void> saveAttemptsBatch(List<GrammarAttempt> attempts) {
    return _guardDatabase('saveAttemptsBatch', () async {
      if (attempts.isEmpty) {
        return;
      }
      final companions = attempts
          .map(_mapAttemptToCompanion)
          .toList(growable: false);
      await _grammarDao.upsertAttemptsBatch(companions);
    });
  }

  db.GrammarAttemptsCompanion _mapAttemptToCompanion(GrammarAttempt attempt) {
    return db.GrammarAttemptsCompanion(
      sentenceId: Value(attempt.sentenceId),
      isCorrect: Value(attempt.isCorrect),
      wrongCount: Value(attempt.wrongCount),
      lastAttemptedAt: Value(attempt.lastAttemptedAt.toUtc()),
      updatedAt: Value(attempt.updatedAt.toUtc()),
      isDirty: Value(attempt.isDirty),
    );
  }

  /// 저장된 모든 Track 2 풀이 기록을 `sentenceId -> GrammarAttempt` 맵으로 조회합니다.
  Future<Map<String, GrammarAttempt>> fetchAllAttemptsBySentenceId() {
    return _guardDatabase('fetchAllAttemptsBySentenceId', () async {
      final rows = await _grammarDao.selectAllAttempts();
      final attemptsMap = <String, GrammarAttempt>{
        for (final row in rows)
          row.sentenceId: GrammarAttempt(
            sentenceId: row.sentenceId,
            isCorrect: row.isCorrect,
            wrongCount: row.wrongCount,
            lastAttemptedAt: row.lastAttemptedAt,
            updatedAt: row.updatedAt,
            isDirty: row.isDirty,
          ),
      };
      return Map<String, GrammarAttempt>.unmodifiable(attemptsMap);
    });
  }

  /// 클라우드 미동기화(`isDirty == true`) Track 2 풀이 기록 목록을 조회합니다.
  Future<List<GrammarAttempt>> fetchDirtyAttempts() {
    return _guardDatabase('fetchDirtyAttempts', () async {
      final rows = await _grammarDao.selectDirtyAttempts();
      return rows
          .map(
            (row) => GrammarAttempt(
              sentenceId: row.sentenceId,
              isCorrect: row.isCorrect,
              wrongCount: row.wrongCount,
              lastAttemptedAt: row.lastAttemptedAt,
              updatedAt: row.updatedAt,
              isDirty: row.isDirty,
            ),
          )
          .toList(growable: false);
    });
  }

  /// 동기화 완료된 Track 2 풀이 기록의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<void> markAttemptsAsSynced(
    Map<String, DateTime> syncedUpdatedAtBySentenceId,
  ) {
    return _guardDatabase('markAttemptsAsSynced', () async {
      if (syncedUpdatedAtBySentenceId.isEmpty) {
        return;
      }
      await _grammarDao.clearAttemptsDirtyFlags(syncedUpdatedAtBySentenceId);
    });
  }

  /// 로컬 DB의 모든 Track 2 구문 풀이 기록을 초기화합니다.
  Future<void> clearAllAttempts() {
    return _guardDatabase('clearAllAttempts', () async {
      await _grammarDao.deleteAllAttempts();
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

  Future<Map<String, List<String>>> _fetchWordLinksMap(
    Iterable<String> sentenceIds,
  ) async {
    final idList = sentenceIds.toSet().toList(growable: false);
    if (idList.isEmpty) {
      return const <String, List<String>>{};
    }
    final links = await _grammarDao.selectWordLinksForSentences(idList);
    final grouped = <String, List<String>>{};
    for (final link in links) {
      grouped.putIfAbsent(link.sentenceId, () => <String>[]).add(link.wordId);
    }
    return grouped;
  }

  GrammarSentence _mapRowToDomain(
    db.GrammarSentence row,
    List<String> linkedWordIds,
  ) {
    final chunks = (jsonDecode(row.chunksJson) as List<Object?>)
        .map((item) => ChunkToken.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);
    final scrambleTokens = (jsonDecode(row.scrambleTokensJson) as List<Object?>)
        .cast<String>()
        .toList(growable: false);

    return GrammarSentence(
      id: row.id,
      englishText: row.englishText,
      koreanTranslation: row.koreanTranslation,
      grammarCategory: GrammarCategory.values.byName(row.grammarCategory),
      curriculumFormId: row.curriculumFormId,
      curriculumFormName: row.curriculumFormName,
      recommendedSchoolLevel: SchoolLevel.values.byName(
        row.recommendedSchoolLevel,
      ),
      linkedWordIds: List<String>.unmodifiable(linkedWordIds),
      chunks: chunks,
      scrambleTokens: scrambleTokens,
    );
  }
}
