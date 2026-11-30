import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_sentences_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/words_table.dart';

/// 문장([GrammarSentences])과 기본 어휘([Words]) 간의 다대다(N:M) 조인 테이블입니다.
///
/// Track 2에서 Track 1 학습 완료·오답 단어가 포함된 문장을 O(log N)으로 우선 조회합니다.
@TableIndex(name: 'idx_sentence_word_links_word_id', columns: {#wordId})
class SentenceWordLinks extends Table {
  /// 연결된 문장 ID.
  TextColumn get sentenceId =>
      text().references(GrammarSentences, #id, onDelete: KeyAction.cascade)();

  /// 문장에 포함된 기본 어휘 ID.
  TextColumn get wordId =>
      text().references(Words, #id, onDelete: KeyAction.cascade)();

  @override
  Set<Column<Object>> get primaryKey => {sentenceId, wordId};
}
