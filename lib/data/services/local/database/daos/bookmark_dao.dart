import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/user_bookmarks_table.dart';

part 'bookmark_dao.g.dart';

/// 통합 단어·구문 북마크 테이블([UserBookmarks])의 Drift SQL 쿼리를 담당하는 DAO입니다.
@DriftAccessor(tables: <Type>[UserBookmarks])
class BookmarkDao extends DatabaseAccessor<AppDatabase>
    with _$BookmarkDaoMixin {
  /// [attachedDatabase]에 연결된 [BookmarkDao]를 생성합니다.
  BookmarkDao(super.attachedDatabase);

  /// Tombstone(`isBookmarked == false`)을 포함한 전체 북마크 행을 조회합니다.
  Future<List<UserBookmarkRow>> selectAllBookmarks() {
    return select(userBookmarks).get();
  }

  /// 특정 종류([itemTypeName])에서 현재 활성화된(`isBookmarked == true`) 항목을
  /// 최근 수정 순으로 조회합니다.
  Future<List<UserBookmarkRow>> selectActiveByType(String itemTypeName) {
    return (select(userBookmarks)
          ..where(
            (table) =>
                table.itemType.equals(itemTypeName) &
                table.isBookmarked.equals(true),
          )
          ..orderBy(<OrderingTerm Function(UserBookmarks)>[
            (table) => OrderingTerm.desc(table.updatedAt),
          ]))
        .get();
  }

  /// 특정 종류([itemTypeName])의 활성 북마크 목록 변경을 실시간 스트림으로 관찰합니다.
  Stream<List<UserBookmarkRow>> watchActiveByType(String itemTypeName) {
    return (select(userBookmarks)
          ..where(
            (table) =>
                table.itemType.equals(itemTypeName) &
                table.isBookmarked.equals(true),
          )
          ..orderBy(<OrderingTerm Function(UserBookmarks)>[
            (table) => OrderingTerm.desc(table.updatedAt),
          ]))
        .watch();
  }

  /// 북마크 행을 저장(`UPSERT`)합니다.
  Future<void> upsertBookmark(UserBookmarksCompanion entry) {
    return into(userBookmarks).insertOnConflictUpdate(entry);
  }

  /// 여러 북마크 행 [entries]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  ///
  /// 클라우드 동기화 시 Tombstone 포함 전체 북마크 변경분을 한 번에 반영합니다.
  Future<void> upsertBookmarksBatch(
    List<UserBookmarksCompanion> entries,
  ) async {
    if (entries.isEmpty) {
      return;
    }
    await batch((batchExecutor) {
      batchExecutor.insertAllOnConflictUpdate(userBookmarks, entries);
    });
  }

  /// 클라우드 미동기화(`isDirty == true`) 북마크 행 목록을 조회합니다.
  Future<List<UserBookmarkRow>> selectDirtyBookmarks() {
    return (select(
      userBookmarks,
    )..where((table) => table.isDirty.equals(true))).get();
  }

  /// 동기화 완료된 북마크의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  ///
  /// 원격 Push 도중 로컬에서 북마크가 다시 토글된 경우(`updatedAt > pushedUpdatedAt`)에는
  /// `isDirty = true`를 유지해 다음 동기화에서 누락되지 않도록 보호합니다.
  Future<void> clearDirtyFlags(
    Map<String, DateTime> syncedUpdatedAtByBookmarkId,
  ) async {
    if (syncedUpdatedAtByBookmarkId.isEmpty) {
      return;
    }
    await transaction(() async {
      for (final entry in syncedUpdatedAtByBookmarkId.entries) {
        await (update(userBookmarks)..where(
              (table) =>
                  table.bookmarkId.equals(entry.key) &
                  table.updatedAt.isSmallerOrEqualValue(entry.value.toUtc()),
            ))
            .write(const UserBookmarksCompanion(isDirty: Value(false)));
      }
    });
  }

  /// 로그아웃·계정 탈퇴 시 로컬에 저장된 모든 북마크 행을 삭제합니다.
  Future<void> deleteAllBookmarks() async {
    await delete(userBookmarks).go();
  }
}
