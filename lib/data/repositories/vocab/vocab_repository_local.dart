import 'package:k_voca_3000/data/repositories/vocab/vocab_repository.dart';
import 'package:k_voca_3000/data/services/local/vocab_local_service.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [VocabLocalService]를 통해 기본 어휘를 조회하는 [VocabRepository] 구현체입니다.
final class VocabRepositoryLocal implements VocabRepository {
  /// [vocabLocalService]를 주입받아 [VocabRepositoryLocal]을 생성합니다.
  const VocabRepositoryLocal({required this._vocabLocalService});

  final VocabLocalService _vocabLocalService;

  @override
  Future<Result<List<Word>>> getWordsByLevels(Set<WordLevel> levels) async {
    try {
      final words = await _vocabLocalService.fetchWordsByLevels(levels);
      return Result.ok(words);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Word?>> getWordById(String wordId) async {
    try {
      final word = await _vocabLocalService.fetchWordById(wordId);
      return Result.ok(word);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<Word>>> getWordsByIds(Iterable<String> wordIds) async {
    try {
      final words = await _vocabLocalService.fetchWordsByIds(wordIds);
      return Result.ok(words);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<Word>>> searchWords(String query, {int limit = 50}) async {
    try {
      final words = await _vocabLocalService.searchWords(query, limit: limit);
      return Result.ok(words);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Map<WordLevel, int>>> countWordsByLevel() async {
    try {
      final counts = await _vocabLocalService.countWordsByLevel();
      return Result.ok(counts);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
