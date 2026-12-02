import 'package:drift/drift.dart';

/// 날짜(`YYYY-MM-DD`)별 단어·구문 누적 학습량을 저장하는 학습 잔디용 테이블입니다.
@DataClassName('DailyStudyLogRow')
@TableIndex(name: 'idx_daily_study_logs_is_dirty', columns: {#isDirty})
class DailyStudyLogs extends Table {
  /// 로컬 기준 날짜 키 (`YYYY-MM-DD`).
  TextColumn get dateKey => text()();

  /// 해당 날짜에 학습(평가) 완료한 Track 1 단어 수.
  IntColumn get vocabCount => integer().withDefault(const Constant(0))();

  /// 해당 날짜에 풀이 완료한 Track 2 구문 문장 수.
  IntColumn get grammarCount => integer().withDefault(const Constant(0))();

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  /// 클라우드 미동기화 변경 여부.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {dateKey};
}
