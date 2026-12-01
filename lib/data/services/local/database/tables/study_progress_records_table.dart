import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/tables/words_table.dart';

/// 사용자별 FSRS-5 단어 학습 진도 및 클라우드 동기화 상태를 저장하는 테이블입니다.
@TableIndex(name: 'idx_study_progress_due_at', columns: {#dueAt})
@TableIndex(name: 'idx_study_progress_is_dirty', columns: {#isDirty})
class StudyProgressRecords extends Table {
  /// 대상 단어 ID (1:1, 정적 번들 갱신 시 사용자 기록 보호를 위해 restrict 적용).
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.restrict)();

  /// FSRS-5 기억 안정성 (Stability, 일 단위).
  RealColumn get stability => real()();

  /// FSRS-5 카드 난이도 (Difficulty, 1.0 ~ 10.0).
  RealColumn get difficulty => real()();

  /// 직전 복습 이후 경과 일수.
  IntColumn get elapsedDays => integer()();

  /// 다음 복습까지 예정된 간격 일수.
  IntColumn get scheduledDays => integer()();

  /// 누적 복습 횟수.
  IntColumn get repetitions => integer()();

  /// 누적 오답(Again) 횟수 — Track 2 우선순위 조인 가중치에 활용.
  IntColumn get lapses => integer()();

  /// FSRS 상태 (`newCard`, `learning`, `review`, `relearning`).
  TextColumn get state => text()();

  /// 다음 복습 예정 시각 (UTC).
  DateTimeColumn get dueAt => dateTime()();

  /// 마지막 복습 시각 (UTC).
  DateTimeColumn get lastReviewedAt => dateTime().nullable()();

  /// 클라우드 LWW(Last-Write-Wins) 병합용 최종 수정 시각 (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  /// 클라우드 미동기화 변경 여부 (`true`이면 다음 동기화 배치 대상).
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  /// 사용자가 확실히 아는 단어로 표시해 반복 출제에서 제외할지 여부.
  BoolColumn get isExcluded => boolean().withDefault(const Constant(false))();

  @override
  Set<Column<Object>> get primaryKey => {wordId};
}
