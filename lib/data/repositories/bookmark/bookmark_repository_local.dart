import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository.dart';
import 'package:k_voca_3000/data/services/local/bookmark_local_service.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [BookmarkLocalService]를 통해 단어·구문 북마크를 영속화하는 [BookmarkRepository] 구현체입니다.
final class BookmarkRepositoryLocal implements BookmarkRepository {
  /// [bookmarkLocalService]를 주입받아 [BookmarkRepositoryLocal]을 생성합니다.
  const BookmarkRepositoryLocal({required this._bookmarkLocalService});

  final BookmarkLocalService _bookmarkLocalService;

  @override
  Future<Result<Map<String, UserBookmark>>> getAllBookmarksMap() async {
    try {
      final bookmarks = await _bookmarkLocalService.fetchAllBookmarksMap();
      return Result.ok(bookmarks);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<Set<String>>> getActiveIdsByType(
    BookmarkItemType itemType,
  ) async {
    try {
      final ids = await _bookmarkLocalService.fetchActiveIdsByType(itemType);
      return Result.ok(ids);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Stream<Set<String>> watchActiveIdsByType(BookmarkItemType itemType) {
    return _bookmarkLocalService.watchActiveIdsByType(itemType);
  }

  @override
  Future<Result<void>> saveBookmark(UserBookmark bookmark) async {
    try {
      await _bookmarkLocalService.saveBookmark(bookmark);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> saveBookmarksBatch(List<UserBookmark> bookmarks) async {
    try {
      await _bookmarkLocalService.saveBookmarksBatch(bookmarks);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> setBookmarked({
    required BookmarkItemType itemType,
    required String itemId,
    required bool isBookmarked,
    DateTime? updatedAt,
  }) {
    return saveBookmark(
      UserBookmark(
        itemType: itemType,
        itemId: itemId,
        isBookmarked: isBookmarked,
        updatedAt: (updatedAt ?? DateTime.now()).toUtc(),
        isDirty: true,
      ),
    );
  }

  @override
  Future<Result<List<UserBookmark>>> getDirtyBookmarks() async {
    try {
      final dirty = await _bookmarkLocalService.fetchDirtyBookmarks();
      return Result.ok(dirty);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> markBookmarksAsSynced(
    Map<String, DateTime> syncedUpdatedAtByBookmarkId,
  ) async {
    try {
      await _bookmarkLocalService.markBookmarksAsSynced(
        syncedUpdatedAtByBookmarkId,
      );
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<void>> clearAllBookmarks() async {
    try {
      await _bookmarkLocalService.clearAllBookmarks();
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
