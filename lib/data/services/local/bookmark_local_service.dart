import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/bookmark_dao.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// [BookmarkDao]를 감싸 Drift 타입과 [UserBookmark] 도메인 모델 간 변환 및
/// 예외 정규화를 전담하는 로컬 서비스입니다.
final class BookmarkLocalService {
  /// [bookmarkDao]를 주입받아 [BookmarkLocalService]를 생성합니다.
  const BookmarkLocalService({required this._bookmarkDao});

  final BookmarkDao _bookmarkDao;

  /// Tombstone을 포함한 전체 북마크를 `bookmarkId -> UserBookmark` 맵으로 조회합니다.
  Future<Map<String, UserBookmark>> fetchAllBookmarksMap() {
    return _guardDatabase('fetchAllBookmarksMap', () async {
      final rows = await _bookmarkDao.selectAllBookmarks();
      return Map<String, UserBookmark>.unmodifiable(<String, UserBookmark>{
        for (final row in rows) row.bookmarkId: _mapRowToDomain(row),
      });
    });
  }

  /// 지정한 [itemType]에서 활성화된(`isBookmarked == true`) 항목 ID 집합을 조회합니다.
  Future<Set<String>> fetchActiveIdsByType(BookmarkItemType itemType) {
    return _guardDatabase('fetchActiveIdsByType', () async {
      final rows = await _bookmarkDao.selectActiveByType(itemType.name);
      return Set<String>.unmodifiable(rows.map((row) => row.itemId));
    });
  }

  /// 지정한 [itemType]의 활성 북마크 ID 집합 변경을 실시간 스트림으로 관찰합니다.
  Stream<Set<String>> watchActiveIdsByType(BookmarkItemType itemType) {
    return _bookmarkDao
        .watchActiveByType(itemType.name)
        .map(
          (rows) => Set<String>.unmodifiable(rows.map((row) => row.itemId)),
        );
  }

  /// 북마크 상태 [bookmark]를 로컬 DB에 저장(`UPSERT`)합니다.
  Future<void> saveBookmark(UserBookmark bookmark) {
    return _guardDatabase('saveBookmark', () async {
      await _bookmarkDao.upsertBookmark(_mapDomainToCompanion(bookmark));
    });
  }

  /// 여러 북마크 상태 [bookmarks]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<void> saveBookmarksBatch(List<UserBookmark> bookmarks) {
    return _guardDatabase('saveBookmarksBatch', () async {
      if (bookmarks.isEmpty) {
        return;
      }
      final companions = bookmarks
          .map(_mapDomainToCompanion)
          .toList(growable: false);
      await _bookmarkDao.upsertBookmarksBatch(companions);
    });
  }

  db.UserBookmarksCompanion _mapDomainToCompanion(UserBookmark bookmark) {
    return db.UserBookmarksCompanion(
      bookmarkId: Value(bookmark.bookmarkId),
      itemType: Value(bookmark.itemType.name),
      itemId: Value(bookmark.itemId),
      isBookmarked: Value(bookmark.isBookmarked),
      updatedAt: Value(bookmark.updatedAt.toUtc()),
      isDirty: Value(bookmark.isDirty),
    );
  }

  /// 클라우드 미동기화(`isDirty == true`) 북마크 목록을 조회합니다.
  Future<List<UserBookmark>> fetchDirtyBookmarks() {
    return _guardDatabase('fetchDirtyBookmarks', () async {
      final rows = await _bookmarkDao.selectDirtyBookmarks();
      return rows.map(_mapRowToDomain).toList(growable: false);
    });
  }

  /// 동기화 완료된 북마크의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<void> markBookmarksAsSynced(
    Map<String, DateTime> syncedUpdatedAtByBookmarkId,
  ) {
    return _guardDatabase('markBookmarksAsSynced', () async {
      if (syncedUpdatedAtByBookmarkId.isEmpty) {
        return;
      }
      await _bookmarkDao.clearDirtyFlags(syncedUpdatedAtByBookmarkId);
    });
  }

  /// 로그아웃·계정 탈퇴 시 로컬 DB의 모든 북마크 데이터를 초기화합니다.
  Future<void> clearAllBookmarks() {
    return _guardDatabase('clearAllBookmarks', () async {
      await _bookmarkDao.deleteAllBookmarks();
    });
  }

  Future<T> _guardDatabase<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw LocalDatabaseException(operation: operation, cause: error);
    }
  }

  UserBookmark _mapRowToDomain(db.UserBookmarkRow row) {
    return UserBookmark(
      itemType: BookmarkItemType.values.byName(row.itemType),
      itemId: row.itemId,
      isBookmarked: row.isBookmarked,
      updatedAt: row.updatedAt,
      isDirty: row.isDirty,
    );
  }
}
