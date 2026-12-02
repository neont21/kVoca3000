import 'package:drift/drift.dart';

/// 사용자의 Track 1·Track 2 학습 옵션과 클라우드 동기화 상태를 저장하는 단일 행 테이블입니다.
class UserPreferencesRecords extends Table {
  /// 단일 설정 레코드 고정 키 (`'default'`).
  TextColumn get id => text()();

  /// 선택된 Track 1 단어 수준 목록 JSON 배열.
  TextColumn get selectedWordLevelsJson => text()();

  /// 확실히 아는 단어(`확실함`/`쉬움`) 숨기기 옵션 활성화 여부.
  BoolColumn get hideMasteredWords =>
      boolean().withDefault(const Constant(false))();

  /// 선택된 Track 2 문법 카테고리 목록 JSON 배열.
  TextColumn get selectedGrammarCategoriesJson => text()();

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  /// 클라우드 미동기화 변경 여부.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
