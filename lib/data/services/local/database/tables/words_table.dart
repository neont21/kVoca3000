import 'package:drift/drift.dart';

/// 기본 어휘 3,000단어를 저장하는 테이블입니다.
@TableIndex(name: 'idx_words_level', columns: {#level})
@TableIndex(name: 'idx_words_headword', columns: {#headword})
class Words extends Table {
  /// 단어 고유 식별자 (`w_0001` ~ `w_3000`).
  TextColumn get id => text()();

  /// 대표 표제어.
  TextColumn get headword => text()();

  /// 권장 수준 (`elementary`, `common`, `highSchool`).
  TextColumn get level => text()();

  /// 슬래시 이형 표기 목록 JSON 배열.
  TextColumn get variantsJson => text().withDefault(const Constant('[]'))();

  /// 원문 괄호 명시 파생어 목록 JSON 배열.
  TextColumn get derivativesJson => text().withDefault(const Constant('[]'))();

  /// 국제음성기호(IPA) 발음 표기.
  TextColumn get phoneticIpa => text().nullable()();

  /// 품사별 한국어 핵심 뜻(최대 3개) JSON 배열.
  TextColumn get sensesJson => text().withDefault(const Constant('[]'))();

  /// Track 1 플래시카드 대표 예문 ID.
  TextColumn get exampleSentenceId => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
