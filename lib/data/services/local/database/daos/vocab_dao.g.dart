// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'vocab_dao.dart';

// ignore_for_file: type=lint
mixin _$VocabDaoMixin on DatabaseAccessor<AppDatabase> {
  $WordsTable get words => attachedDatabase.words;
  VocabDaoManager get managers => VocabDaoManager(this);
}

class VocabDaoManager {
  final _$VocabDaoMixin _db;
  VocabDaoManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db.attachedDatabase, _db.words);
}
