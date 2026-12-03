import 'package:drift/drift.dart';

/// 사용자의 단어·구문 통합 북마크 상태(Tombstone LWW 동기화 포함)를 저장하는 테이블입니다.
@DataClassName('UserBookmarkRow')
@TableIndex(
  name: 'idx_user_bookmarks_type_active',
  columns: {#itemType, #isBookmarked},
)
@TableIndex(name: 'idx_user_bookmarks_is_dirty', columns: {#isDirty})
class UserBookmarks extends Table {
  /// `{itemType}_{itemId}` 형식의 결정적 기본 키 (Firestore 문서 ID와 1:1 일치).
  TextColumn get bookmarkId => text()();

  /// 북마크 대상 종류 (`word` 또는 `sentence`).
  TextColumn get itemType => text()();

  /// 대상 항목의 고유 식별자 (`wordId` 또는 `sentenceId`).
  TextColumn get itemId => text()();

  /// 현재 북마크 활성화 여부 (`false`는 LWW 동기화용 해제 Tombstone).
  BoolColumn get isBookmarked => boolean().withDefault(const Constant(true))();

  /// 클라우드 LWW 병합용 최종 수정 시각 (UTC).
  DateTimeColumn get updatedAt => dateTime()();

  /// 클라우드 미동기화 변경 여부.
  BoolColumn get isDirty => boolean().withDefault(const Constant(true))();

  @override
  Set<Column<Object>> get primaryKey => {bookmarkId};
}
