import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/study_progress_dao.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// [StudyProgressDao]를 감싸 Drift 타입과 [StudyProgress] 도메인 모델 간 변환 및
/// 예외 정규화를 전담하는 로컬 서비스입니다.
final class StudyProgressLocalService {
  /// [studyProgressDao]를 주입받아 [StudyProgressLocalService]를 생성합니다.
  const StudyProgressLocalService({required this._studyProgressDao});

  final StudyProgressDao _studyProgressDao;

  /// 특정 단어 [wordId]의 학습 진도를 조회합니다.
  Future<StudyProgress?> fetchByWordId(String wordId) {
    return _guardDatabase('fetchByWordId', () async {
      final row = await _studyProgressDao.selectByWordId(wordId);
      return row == null ? null : _mapRowToDomain(row);
    });
  }

  /// 기준 시각 [asOf] 이전에 복습 기한이 도래한 진도 목록을 조회합니다.
  Future<List<StudyProgress>> fetchDueRecords({
    required DateTime asOf,
    int limit = 100,
  }) {
    return _guardDatabase('fetchDueRecords', () async {
      final rows = await _studyProgressDao.selectDueRecords(
        utcAsOf: asOf.toUtc(),
        limit: limit,
      );
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 저장된 전체 학습 진도를 `wordId -> StudyProgress` 맵으로 조회합니다.
  Future<Map<String, StudyProgress>> fetchAllProgressMap() {
    return _guardDatabase('fetchAllProgressMap', () async {
      final rows = await _studyProgressDao.selectAll();
      final progressMap = <String, StudyProgress>{
        for (final row in rows) row.wordId: _mapRowToDomain(row),
      };
      return Map<String, StudyProgress>.unmodifiable(progressMap);
    });
  }

  /// 학습 진도 변경 사항을 `wordId -> StudyProgress` 불변 맵 스트림으로 관찰합니다.
  Stream<Map<String, StudyProgress>> watchAllProgressMap() {
    return _studyProgressDao.watchAll().map(
      (rows) => Map<String, StudyProgress>.unmodifiable(<String, StudyProgress>{
        for (final row in rows) row.wordId: _mapRowToDomain(row),
      }),
    );
  }

  /// 단어 학습 진도 [progress]를 저장(`UPSERT`)합니다.
  Future<void> saveProgress(StudyProgress progress) {
    return _guardDatabase('saveProgress', () async {
      await _studyProgressDao.upsertProgress(_mapDomainToCompanion(progress));
    });
  }

  /// 여러 단어 학습 진도 [progressList]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<void> saveProgressBatch(List<StudyProgress> progressList) {
    return _guardDatabase('saveProgressBatch', () async {
      if (progressList.isEmpty) {
        return;
      }
      final companions = progressList
          .map(_mapDomainToCompanion)
          .toList(growable: false);
      await _studyProgressDao.upsertProgressBatch(companions);
    });
  }

  db.StudyProgressRecordsCompanion _mapDomainToCompanion(
    StudyProgress progress,
  ) {
    return db.StudyProgressRecordsCompanion(
      wordId: Value(progress.wordId),
      stability: Value(progress.stability),
      difficulty: Value(progress.difficulty),
      elapsedDays: Value(progress.elapsedDays),
      scheduledDays: Value(progress.scheduledDays),
      repetitions: Value(progress.repetitions),
      lapses: Value(progress.lapses),
      state: Value(progress.state.name),
      dueAt: Value(progress.dueAt.toUtc()),
      lastReviewedAt: Value(progress.lastReviewedAt?.toUtc()),
      updatedAt: Value(progress.updatedAt.toUtc()),
      isDirty: Value(progress.isDirty),
      isExcluded: Value(progress.isExcluded),
    );
  }

  /// 클라우드 미동기화(`isDirty == true`) 레코드 목록을 조회합니다.
  Future<List<StudyProgress>> fetchDirtyRecords() {
    return _guardDatabase('fetchDirtyRecords', () async {
      final rows = await _studyProgressDao.selectDirtyRecords();
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 동기화 완료된 [wordIds]의 `isDirty` 플래그를 `false`로 일괄 갱신합니다.
  Future<void> markAsSynced(Iterable<String> wordIds) {
    return _guardDatabase('markAsSynced', () async {
      final idList = wordIds.toSet().toList(growable: false);
      if (idList.isEmpty) {
        return;
      }
      await _studyProgressDao.clearDirtyFlags(idList);
    });
  }

  /// 로컬 DB의 모든 단어 학습 진도를 초기화합니다.
  Future<void> clearAllProgress() {
    return _guardDatabase('clearAllProgress', () async {
      await _studyProgressDao.deleteAllRecords();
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

  StudyProgress _mapRowToDomain(db.StudyProgressRecord row) {
    return StudyProgress(
      wordId: row.wordId,
      stability: row.stability,
      difficulty: row.difficulty,
      elapsedDays: row.elapsedDays,
      scheduledDays: row.scheduledDays,
      repetitions: row.repetitions,
      lapses: row.lapses,
      state: FsrsState.values.byName(row.state),
      dueAt: row.dueAt,
      lastReviewedAt: row.lastReviewedAt,
      updatedAt: row.updatedAt,
      isDirty: row.isDirty,
      isExcluded: row.isExcluded,
    );
  }
}
