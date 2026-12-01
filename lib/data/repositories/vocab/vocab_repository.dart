import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 기본 어휘 3,000단어 조회를 담당하는 Repository 인터페이스입니다.
abstract interface class VocabRepository {
  /// 지정된 [levels] 범위에 속하는 단어 목록을 표제어 오름차순으로 조회합니다.
  Future<Result<List<Word>>> getWordsByLevels(Set<WordLevel> levels);

  /// 고유 식별자 [wordId]에 해당하는 단건 단어를 조회합니다.
  Future<Result<Word?>> getWordById(String wordId);

  /// 여러 [wordIds]에 해당하는 단어 목록을 한 번에 조회합니다.
  Future<Result<List<Word>>> getWordsByIds(Iterable<String> wordIds);

  /// 표제어 접두사 또는 포함 문자열 [query]로 단어를 검색합니다.
  Future<Result<List<Word>>> searchWords(String query, {int limit = 50});

  /// 수준([WordLevel])별 저장된 전체 단어 수를 집계합니다.
  Future<Result<Map<WordLevel, int>>> countWordsByLevel();
}
