// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grammar_dao.dart';

// ignore_for_file: type=lint
mixin _$GrammarDaoMixin on DatabaseAccessor<AppDatabase> {
  $GrammarSentencesTable get grammarSentences =>
      attachedDatabase.grammarSentences;
  $WordsTable get words => attachedDatabase.words;
  $SentenceWordLinksTable get sentenceWordLinks =>
      attachedDatabase.sentenceWordLinks;
  $GrammarAttemptsTable get grammarAttempts => attachedDatabase.grammarAttempts;
  GrammarDaoManager get managers => GrammarDaoManager(this);
}

class GrammarDaoManager {
  final _$GrammarDaoMixin _db;
  GrammarDaoManager(this._db);
  $$GrammarSentencesTableTableManager get grammarSentences =>
      $$GrammarSentencesTableTableManager(
        _db.attachedDatabase,
        _db.grammarSentences,
      );
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db.attachedDatabase, _db.words);
  $$SentenceWordLinksTableTableManager get sentenceWordLinks =>
      $$SentenceWordLinksTableTableManager(
        _db.attachedDatabase,
        _db.sentenceWordLinks,
      );
  $$GrammarAttemptsTableTableManager get grammarAttempts =>
      $$GrammarAttemptsTableTableManager(
        _db.attachedDatabase,
        _db.grammarAttempts,
      );
}
