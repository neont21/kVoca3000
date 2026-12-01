import 'dart:convert';

import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/vocab_dao.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// [VocabDao]를 감싸 Drift 행(Row)과 [Word] 도메인 모델 간 변환 및 예외 정규화를
/// 전담하는 로컬 서비스입니다.
final class VocabLocalService {
  /// [vocabDao]를 주입받아 [VocabLocalService]를 생성합니다.
  const VocabLocalService({required this._vocabDao});

  final VocabDao _vocabDao;

  /// 지정된 [levels]에 속하는 단어를 표제어 오름차순으로 조회합니다.
  Future<List<Word>> fetchWordsByLevels(Set<WordLevel> levels) {
    return _guardDatabase('fetchWordsByLevels', () async {
      if (levels.isEmpty) {
        return const <Word>[];
      }
      final levelNames = levels.map((level) => level.name).toList();
      final rows = await _vocabDao.selectByLevels(levelNames);
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 고유 식별자 [wordId]에 해당하는 단건 단어를 조회합니다.
  Future<Word?> fetchWordById(String wordId) {
    return _guardDatabase('fetchWordById', () async {
      final row = await _vocabDao.selectById(wordId);
      return row == null ? null : _mapRowToDomain(row);
    });
  }

  /// 여러 [wordIds]에 해당하는 단어 목록을 조회합니다.
  Future<List<Word>> fetchWordsByIds(Iterable<String> wordIds) {
    return _guardDatabase('fetchWordsByIds', () async {
      final idList = wordIds.toSet().toList(growable: false);
      if (idList.isEmpty) {
        return const <Word>[];
      }
      final rows = await _vocabDao.selectByIds(idList);
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 검색어 [query]가 표제어에 포함된 단어를 최대 [limit]건 조회합니다.
  Future<List<Word>> searchWords(String query, {int limit = 50}) {
    return _guardDatabase('searchWords', () async {
      final trimmedQuery = query.trim().toLowerCase();
      if (trimmedQuery.isEmpty) {
        return const <Word>[];
      }
      final rows = await _vocabDao.searchByHeadword(trimmedQuery, limit: limit);
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 수준([WordLevel])별 저장된 단어 수를 집계합니다.
  Future<Map<WordLevel, int>> countWordsByLevel() {
    return _guardDatabase('countWordsByLevel', () async {
      final rows = await _vocabDao.selectAll();
      final counts = <WordLevel, int>{
        for (final level in WordLevel.values) level: 0,
      };
      for (final row in rows) {
        final level = WordLevel.values.byName(row.level);
        counts[level] = (counts[level] ?? 0) + 1;
      }
      return Map<WordLevel, int>.unmodifiable(counts);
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

  Word _mapRowToDomain(db.Word row) {
    final variants = (jsonDecode(row.variantsJson) as List<Object?>)
        .cast<String>()
        .toList(growable: false);
    final derivatives = (jsonDecode(row.derivativesJson) as List<Object?>)
        .cast<String>()
        .toList(growable: false);
    final senses = (jsonDecode(row.sensesJson) as List<Object?>)
        .map((item) => WordSense.fromJson(item as Map<String, dynamic>))
        .toList(growable: false);

    return Word(
      id: row.id,
      headword: row.headword,
      level: WordLevel.values.byName(row.level),
      variants: variants,
      explicitDerivatives: derivatives,
      phoneticIpa: row.phoneticIpa,
      senses: senses,
      exampleSentenceId: row.exampleSentenceId,
    );
  }
}
