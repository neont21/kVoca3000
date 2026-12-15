import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository_local.dart';
import 'package:k_voca_3000/data/services/local/bookmark_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/result.dart';

void main() {
  test('BookmarkRepositoryLocal이 단어·구문 북마크 저장, Tombstone 해제, 동기화 및 초기화를 수행한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final repository = BookmarkRepositoryLocal(
      bookmarkLocalService: BookmarkLocalService(
        bookmarkDao: testDatabase.bookmarkDao,
      ),
    );

    final t1 = DateTime.utc(2026, 12, 2, 10);
    final t2 = DateTime.utc(2026, 12, 2, 11);

    await repository.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0001',
      isBookmarked: true,
      updatedAt: t1,
    );
    await repository.setBookmarked(
      itemType: BookmarkItemType.sentence,
      itemId: 's_0001',
      isBookmarked: true,
      updatedAt: t1,
    );

    // 단어·구문 활성 ID가 서로 격리되어 조회되어야 합니다.
    final wordIdsResult = await repository.getActiveIdsByType(
      BookmarkItemType.word,
    );
    switch (wordIdsResult) {
      case Ok(:final value):
        expect(value, const <String>{'w_0001'});
      case Error(:final error):
        fail('단어 북마크 조회 실패: $error');
    }

    final sentenceIdsResult = await repository.getActiveIdsByType(
      BookmarkItemType.sentence,
    );
    switch (sentenceIdsResult) {
      case Ok(:final value):
        expect(value, const <String>{'s_0001'});
      case Error(:final error):
        fail('구문 북마크 조회 실패: $error');
    }

    // 단어 북마크를 해제하면 활성 집합에서는 사라지지만 Tombstone 행과 isDirty는 유지됩니다.
    await repository.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0001',
      isBookmarked: false,
      updatedAt: t2,
    );

    final activeWordsAfterUnbookmark = await repository.getActiveIdsByType(
      BookmarkItemType.word,
    );
    switch (activeWordsAfterUnbookmark) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('단어 북마크 재조회 실패: $error');
    }

    final dirtyResult = await repository.getDirtyBookmarks();
    final dirtyItems = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => fail('미동기화 조회 실패: $error'),
    };
    expect(dirtyItems, hasLength(2));
    final wordTombstone = dirtyItems.firstWhere(
      (item) => item.bookmarkId == 'word_w_0001',
    );
    expect(wordTombstone.isBookmarked, isFalse);

    // 동기화 완료 후 isDirty 해제 및 전체 초기화 검증
    await repository.markBookmarksAsSynced(<String, DateTime>{
      for (final item in dirtyItems) item.bookmarkId: item.updatedAt,
    });
    final dirtyAfterSync = await repository.getDirtyBookmarks();
    switch (dirtyAfterSync) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('동기화 후 조회 실패: $error');
    }

    await repository.clearAllBookmarks();
    final allAfterClear = await repository.getAllBookmarksMap();
    switch (allAfterClear) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('초기화 후 조회 실패: $error');
    }
  });
}
