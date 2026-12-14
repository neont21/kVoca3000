// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user_activity_dao.dart';

// ignore_for_file: type=lint
mixin _$UserActivityDaoMixin on DatabaseAccessor<AppDatabase> {
  $UserPreferencesRecordsTable get userPreferencesRecords =>
      attachedDatabase.userPreferencesRecords;
  $DailyStudyLogsTable get dailyStudyLogs => attachedDatabase.dailyStudyLogs;
  $SyncCheckpointsTable get syncCheckpoints => attachedDatabase.syncCheckpoints;
  UserActivityDaoManager get managers => UserActivityDaoManager(this);
}

class UserActivityDaoManager {
  final _$UserActivityDaoMixin _db;
  UserActivityDaoManager(this._db);
  $$UserPreferencesRecordsTableTableManager get userPreferencesRecords =>
      $$UserPreferencesRecordsTableTableManager(
        _db.attachedDatabase,
        _db.userPreferencesRecords,
      );
  $$DailyStudyLogsTableTableManager get dailyStudyLogs =>
      $$DailyStudyLogsTableTableManager(
        _db.attachedDatabase,
        _db.dailyStudyLogs,
      );
  $$SyncCheckpointsTableTableManager get syncCheckpoints =>
      $$SyncCheckpointsTableTableManager(
        _db.attachedDatabase,
        _db.syncCheckpoints,
      );
}
