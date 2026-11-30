// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'content_sync_dao.dart';

// ignore_for_file: type=lint
mixin _$ContentSyncDaoMixin on DatabaseAccessor<AppDatabase> {
  $ContentVersionsTable get contentVersions => attachedDatabase.contentVersions;
  $WordsTable get words => attachedDatabase.words;
  $GrammarSentencesTable get grammarSentences =>
      attachedDatabase.grammarSentences;
  $SentenceWordLinksTable get sentenceWordLinks =>
      attachedDatabase.sentenceWordLinks;
  ContentSyncDaoManager get managers => ContentSyncDaoManager(this);
}

class ContentSyncDaoManager {
  final _$ContentSyncDaoMixin _db;
  ContentSyncDaoManager(this._db);
  $$ContentVersionsTableTableManager get contentVersions =>
      $$ContentVersionsTableTableManager(
        _db.attachedDatabase,
        _db.contentVersions,
      );
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db.attachedDatabase, _db.words);
  $$GrammarSentencesTableTableManager get grammarSentences =>
      $$GrammarSentencesTableTableManager(
        _db.attachedDatabase,
        _db.grammarSentences,
      );
  $$SentenceWordLinksTableTableManager get sentenceWordLinks =>
      $$SentenceWordLinksTableTableManager(
        _db.attachedDatabase,
        _db.sentenceWordLinks,
      );
}
