import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_sentences_table.dart';

/// Track 2 구문·어순 배열 퀴즈 풀이 이력을 저장하는 테이블입니다.
@TableIndex(name: 'idx_grammar_attempts_is_dirty', columns: {#isDirty})
class GrammarAttempts extends Table {
  /// 풀이 대상 문장 ID (1:1, 정적 문장 갱신 시 사용자 기록 보호를 위해 restrict 적용).
  TextColumn get sentenceId =>
      text().references(GrammarSentences, #id, onDelete: KeyAction.restrict)();

  /// 최근 풀이 정답 여부.
  BoolColumn get isCorrect => boolean()();

  /// 누적 오답 횟수.
  IntColumn get wrongCount => integer().withDefault(const Constant(0))();

  /// 마지막 풀이 시각 (UTC).
  DateTimeColumn get lastAttemptedAt => dateTime()();

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  /// 클라우드 미동기화 변경 여부.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {sentenceId};
}
