import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/study_progress_records_table.dart';

part 'study_progress_dao.g.dart';

/// 사용자별 FSRS-5 학습 진도 테이블([StudyProgressRecords])의 SQL/Drift 쿼리를 담당하는 DAO입니다.
@DriftAccessor(tables: <Type>[StudyProgressRecords])
class StudyProgressDao extends DatabaseAccessor<AppDatabase>
    with _$StudyProgressDaoMixin {
  /// [attachedDatabase]에 연결된 [StudyProgressDao]를 생성합니다.
  StudyProgressDao(super.attachedDatabase);

  /// 특정 단어 [wordId]의 학습 진도 행을 조회합니다.
  Future<StudyProgressRecord?> selectByWordId(String wordId) {
    return (select(
      studyProgressRecords,
    )..where((record) => record.wordId.equals(wordId))).getSingleOrNull();
  }

  /// 기준 UTC 시각 [utcAsOf] 이전에 복습 기한이 도래한 행을 오래된 순으로 조회합니다.
  Future<List<StudyProgressRecord>> selectDueRecords({
    required DateTime utcAsOf,
    int limit = 100,
  }) {
    return (select(studyProgressRecords)
          ..where((record) => record.dueAt.isSmallerOrEqualValue(utcAsOf))
          ..orderBy([(record) => OrderingTerm.asc(record.dueAt)])
          ..limit(limit))
        .get();
  }

  /// 저장된 전체 학습 진도 행을 조회합니다.
  Future<List<StudyProgressRecord>> selectAll() {
    return select(studyProgressRecords).get();
  }

  /// 학습 진도 테이블의 변경 사항을 실시간 스트림으로 관찰합니다.
  Stream<List<StudyProgressRecord>> watchAll() {
    return select(studyProgressRecords).watch();
  }

  /// 단어 학습 진도 [companion]을 저장(`UPSERT`)합니다.
  Future<void> upsertProgress(StudyProgressRecordsCompanion companion) async {
    await into(studyProgressRecords).insertOnConflictUpdate(companion);
  }

  /// 여러 단어 학습 진도 [companions]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  ///
  /// 클라우드 초기 동기화처럼 대량 레코드를 반영할 때 행 단위 `fsync` 병목을 방지합니다.
  Future<void> upsertProgressBatch(
    List<StudyProgressRecordsCompanion> companions,
  ) async {
    if (companions.isEmpty) {
      return;
    }
    await batch((batchExecutor) {
      batchExecutor.insertAllOnConflictUpdate(studyProgressRecords, companions);
    });
  }

  /// 클라우드 미동기화(`isDirty == true`) 행 목록을 조회합니다.
  Future<List<StudyProgressRecord>> selectDirtyRecords() {
    return (select(
      studyProgressRecords,
    )..where((record) => record.isDirty.equals(true))).get();
  }

  /// 동기화 완료된 단어 진도의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  ///
  /// 원격 Push 도중 로컬에서 다시 수정된 레코드(`updatedAt > pushedUpdatedAt`)는
  /// `isDirty = true`를 그대로 유지해 다음 동기화 주기에 누락 없이 업로드됩니다.
  Future<void> clearDirtyFlags(
    Map<String, DateTime> syncedUpdatedAtByWordId,
  ) async {
    if (syncedUpdatedAtByWordId.isEmpty) {
      return;
    }
    await transaction(() async {
      for (final entry in syncedUpdatedAtByWordId.entries) {
        await (update(studyProgressRecords)..where(
              (record) =>
                  record.wordId.equals(entry.key) &
                  record.updatedAt.isSmallerOrEqualValue(entry.value.toUtc()),
            ))
            .write(const StudyProgressRecordsCompanion(isDirty: Value(false)));
      }
    });
  }

  /// 로컬에 저장된 모든 단어 학습 진도 행을 삭제합니다(로그아웃·계정 탈퇴 시 초기화용).
  Future<void> deleteAllRecords() async {
    await delete(studyProgressRecords).go();
  }
}
