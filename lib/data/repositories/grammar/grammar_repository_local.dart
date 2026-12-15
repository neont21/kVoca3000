import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/services/local/grammar_local_service.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [GrammarLocalService]를 통해 구문 및 풀이 기록을 관리하는 [GrammarRepository] 구현체입니다.
final class GrammarRepositoryLocal implements GrammarRepository {
  /// [grammarLocalService]를 주입받아 [GrammarRepositoryLocal]을 생성합니다.
  const GrammarRepositoryLocal({required this._grammarLocalService});

  final GrammarLocalService _grammarLocalService;

  @override
  Future<Result<GrammarSentence?>> getSentenceById(String sentenceId) async {
    try {
      final sentence = await _grammarLocalService.fetchSentenceById(sentenceId);
      return Result.ok(sentence);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<GrammarSentence>>> getSentencesByCategories(
    Set<GrammarCategory> categories,
  ) async {
    try {
      final sentences = await _grammarLocalService.fetchSentencesByCategories(
        categories,
      );
      return Result.ok(sentences);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<GrammarSentence>>> getSentencesLinkedToWords({
    required Set<String> wordIds,
    Set<GrammarCategory> categories = const <GrammarCategory>{},
  }) async {
    try {
      final sentences = await _grammarLocalService.fetchSentencesLinkedToWords(
        wordIds: wordIds,
        categories: categories,
      );
      return Result.ok(sentences);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveAttempt(GrammarAttempt attempt) async {
    try {
      await _grammarLocalService.saveAttempt(attempt);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveAttemptsBatch(List<GrammarAttempt> attempts) async {
    try {
      await _grammarLocalService.saveAttemptsBatch(attempts);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Map<String, GrammarAttempt>>> getAllAttemptsBySentenceId() async {
    try {
      final attempts =
          await _grammarLocalService.fetchAllAttemptsBySentenceId();
      return Result.ok(attempts);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<GrammarAttempt>>> getDirtyAttempts() async {
    try {
      final dirty = await _grammarLocalService.fetchDirtyAttempts();
      return Result.ok(dirty);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> markAttemptsAsSynced(
    Map<String, DateTime> syncedUpdatedAtBySentenceId,
  ) async {
    try {
      await _grammarLocalService.markAttemptsAsSynced(
        syncedUpdatedAtBySentenceId,
      );
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> clearAllAttempts() async {
    try {
      await _grammarLocalService.clearAllAttempts();
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
