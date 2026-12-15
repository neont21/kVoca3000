import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/services/local/study_progress_local_service.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [StudyProgressLocalService]를 통해 FSRS-5 학습 진도를 관리하는 [StudyProgressRepository] 구현체입니다.
final class StudyProgressRepositoryLocal implements StudyProgressRepository {
  /// [studyProgressLocalService]를 주입받아 [StudyProgressRepositoryLocal]을 생성합니다.
  const StudyProgressRepositoryLocal({
    required this._studyProgressLocalService,
  });

  final StudyProgressLocalService _studyProgressLocalService;

  @override
  Future<Result<StudyProgress?>> getProgressByWordId(String wordId) async {
    try {
      final progress = await _studyProgressLocalService.fetchByWordId(wordId);
      return Result.ok(progress);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<StudyProgress>>> getDueProgress({
    required DateTime asOf,
    int limit = 100,
  }) async {
    try {
      final dueList = await _studyProgressLocalService.fetchDueRecords(
        asOf: asOf,
        limit: limit,
      );
      return Result.ok(dueList);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Map<String, StudyProgress>>> getAllProgressMap() async {
    try {
      final progressMap = await _studyProgressLocalService.fetchAllProgressMap();
      return Result.ok(progressMap);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Stream<Map<String, StudyProgress>> watchAllProgressMap() {
    return _studyProgressLocalService.watchAllProgressMap();
  }

  @override
  Future<Result<void>> saveProgress(StudyProgress progress) async {
    try {
      await _studyProgressLocalService.saveProgress(progress);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveProgressBatch(
    List<StudyProgress> progressList,
  ) async {
    try {
      await _studyProgressLocalService.saveProgressBatch(progressList);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<List<StudyProgress>>> getDirtyProgress() async {
    try {
      final dirtyList = await _studyProgressLocalService.fetchDirtyRecords();
      return Result.ok(dirtyList);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> markAsSynced(
    Map<String, DateTime> syncedUpdatedAtByWordId,
  ) async {
    try {
      await _studyProgressLocalService.markAsSynced(syncedUpdatedAtByWordId);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> clearAllProgress() async {
    try {
      await _studyProgressLocalService.clearAllProgress();
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
