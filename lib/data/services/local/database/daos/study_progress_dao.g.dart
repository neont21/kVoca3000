// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'study_progress_dao.dart';

// ignore_for_file: type=lint
mixin _$StudyProgressDaoMixin on DatabaseAccessor<AppDatabase> {
  $WordsTable get words => attachedDatabase.words;
  $StudyProgressRecordsTable get studyProgressRecords =>
      attachedDatabase.studyProgressRecords;
  StudyProgressDaoManager get managers => StudyProgressDaoManager(this);
}

class StudyProgressDaoManager {
  final _$StudyProgressDaoMixin _db;
  StudyProgressDaoManager(this._db);
  $$WordsTableTableManager get words =>
      $$WordsTableTableManager(_db.attachedDatabase, _db.words);
  $$StudyProgressRecordsTableTableManager get studyProgressRecords =>
      $$StudyProgressRecordsTableTableManager(
        _db.attachedDatabase,
        _db.studyProgressRecords,
      );
}
