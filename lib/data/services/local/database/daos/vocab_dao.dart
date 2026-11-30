import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/words_table.dart';

part 'vocab_dao.g.dart';

/// 기본 어휘 테이블([Words])에 대한 순수 SQL/Drift 쿼리를 담당하는 DAO입니다.
@DriftAccessor(tables: <Type>[Words])
class VocabDao extends DatabaseAccessor<AppDatabase> with _$VocabDaoMixin {
  /// [attachedDatabase]에 연결된 [VocabDao]를 생성합니다.
  VocabDao(super.attachedDatabase);

  /// 지정된 수준 이름 목록 [levelNames]에 속하는 단어를 표제어 오름차순으로 조회합니다.
  Future<List<Word>> selectByLevels(List<String> levelNames) {
    return (select(words)
          ..where((word) => word.level.isIn(levelNames))
          ..orderBy([(word) => OrderingTerm.asc(word.headword)]))
        .get();
  }

  /// 고유 식별자 [wordId]에 해당하는 단건 단어를 조회합니다.
  Future<Word?> selectById(String wordId) {
    return (select(words)..where((word) => word.id.equals(wordId)))
        .getSingleOrNull();
  }

  /// 여러 [wordIds]에 해당하는 단어 목록을 조회합니다.
  Future<List<Word>> selectByIds(List<String> wordIds) {
    return (select(words)..where((word) => word.id.isIn(wordIds))).get();
  }

  /// 소문자 검색어 [loweredQuery]가 표제어에 포함된 단어를 최대 [limit]건 조회합니다.
  Future<List<Word>> searchByHeadword(String loweredQuery, {int limit = 50}) {
    return (select(words)
          ..where((word) => word.headword.lower().contains(loweredQuery))
          ..orderBy([(word) => OrderingTerm.asc(word.headword)])
          ..limit(limit))
        .get();
  }

  /// 저장된 전체 단어 행을 조회합니다.
  Future<List<Word>> selectAll() => select(words).get();
}
