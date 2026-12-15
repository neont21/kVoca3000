import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 단어·구문 통합 북마크 저장 및 클라우드 동기화 메타데이터를 관리하는 Repository 인터페이스입니다.
abstract interface class BookmarkRepository {
  /// Tombstone을 포함한 전체 북마크를 `bookmarkId -> UserBookmark` 맵으로 조회합니다.
  Future<Result<Map<String, UserBookmark>>> getAllBookmarksMap();

  /// 지정한 [itemType]에서 활성화된 북마크 항목 ID 집합을 조회합니다.
  Future<Result<Set<String>>> getActiveIdsByType(BookmarkItemType itemType);

  /// 지정한 [itemType]의 활성 북마크 항목 ID 집합을 실시간 스트림으로 관찰합니다.
  Stream<Set<String>> watchActiveIdsByType(BookmarkItemType itemType);

  /// 북마크 상태 [bookmark]를 로컬 DB에 저장(`UPSERT`)합니다.
  Future<Result<void>> saveBookmark(UserBookmark bookmark);

  /// 여러 북마크 상태 [bookmarks]를 단일 트랜잭션 배치로 일괄 저장(`UPSERT`)합니다.
  Future<Result<void>> saveBookmarksBatch(List<UserBookmark> bookmarks);

  /// 특정 항목([itemType], [itemId])의 북마크 상태를 토글/지정 저장합니다.
  Future<Result<void>> setBookmarked({
    required BookmarkItemType itemType,
    required String itemId,
    required bool isBookmarked,
    DateTime? updatedAt,
  });

  /// 클라우드 미동기화(`isDirty == true`) 북마크 목록을 조회합니다.
  Future<Result<List<UserBookmark>>> getDirtyBookmarks();

  /// 동기화 완료된 북마크의 `isDirty` 플래그를 낙관적 동시성 조건으로 해제합니다.
  Future<Result<void>> markBookmarksAsSynced(
    Map<String, DateTime> syncedUpdatedAtByBookmarkId,
  );

  /// 로그아웃·계정 탈퇴 시 로컬 DB의 모든 북마크 데이터를 초기화합니다.
  Future<Result<void>> clearAllBookmarks();
}
