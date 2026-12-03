// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bookmark_dao.dart';

// ignore_for_file: type=lint
mixin _$BookmarkDaoMixin on DatabaseAccessor<AppDatabase> {
  $UserBookmarksTable get userBookmarks => attachedDatabase.userBookmarks;
  BookmarkDaoManager get managers => BookmarkDaoManager(this);
}

class BookmarkDaoManager {
  final _$BookmarkDaoMixin _db;
  BookmarkDaoManager(this._db);
  $$UserBookmarksTableTableManager get userBookmarks =>
      $$UserBookmarksTableTableManager(_db.attachedDatabase, _db.userBookmarks);
}
