import 'package:drift/drift.dart';

/// Track 1 예문 및 Track 2 구문·문법 학습 문장을 저장하는 테이블입니다.
@TableIndex(name: 'idx_grammar_category', columns: {#grammarCategory})
class GrammarSentences extends Table {
  /// 문장 고유 식별자 (`s_0001` 등).
  TextColumn get id => text()();

  /// 어휘 통제율 100% 영어 원문.
  TextColumn get englishText => text()();

  /// 한국어 번역문.
  TextColumn get koreanTranslation => text()();

  /// 고교 핵심 문법 8대 카테고리 키.
  TextColumn get grammarCategory => text()();

  /// 공식 언어 형식 번호 (1 ~ 40).
  IntColumn get curriculumFormId => integer()();

  /// 공식 언어 형식 영문명.
  TextColumn get curriculumFormName => text()();

  /// 학습 시작 권장 학교급 (`elementary`, `middle`, `high`).
  TextColumn get recommendedSchoolLevel => text()();

  /// 인덱스 기반 끊어 읽기(ChunkToken) JSON 배열.
  TextColumn get chunksJson => text().withDefault(const Constant('[]'))();

  /// 어순 배열 퀴즈용 토큰 JSON 배열.
  TextColumn get scrambleTokensJson =>
      text().withDefault(const Constant('[]'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
