import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';
import 'package:k_voca_3000/data/services/local/database/daos/bookmark_dao.dart';
import 'package:k_voca_3000/data/services/local/database/daos/content_sync_dao.dart';
import 'package:k_voca_3000/data/services/local/database/daos/grammar_dao.dart';
import 'package:k_voca_3000/data/services/local/database/daos/study_progress_dao.dart';
import 'package:k_voca_3000/data/services/local/database/daos/user_activity_dao.dart';
import 'package:k_voca_3000/data/services/local/database/daos/vocab_dao.dart';
import 'package:k_voca_3000/data/services/local/database/tables/content_versions_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/daily_study_logs_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_attempts_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_sentences_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/sentence_word_links_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/study_progress_records_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/sync_checkpoints_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/user_bookmarks_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/user_preferences_records_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/words_table.dart';

part 'app_database.g.dart';

/// 케이보카 3000의 오프라인 우선(Offline-first) Drift 로컬 데이터베이스입니다.
///
/// 모바일(Android/iOS)에서는 SQLite FFI로 동작하며, 웹 지원 시
/// `DriftWebOptions`를 연결해 단일 코드베이스로 `sqlite3.wasm`까지 확장합니다.
@DriftDatabase(
  tables: <Type>[
    ContentVersions,
    Words,
    GrammarSentences,
    SentenceWordLinks,
    StudyProgressRecords,
    GrammarAttempts,
    UserPreferencesRecords,
    DailyStudyLogs,
    UserBookmarks,
    SyncCheckpoints,
  ],
  daos: <Type>[
    VocabDao,
    GrammarDao,
    StudyProgressDao,
    ContentSyncDao,
    UserActivityDao,
    BookmarkDao,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// 프로덕션 환경용 영구 로컬 SQLite 연결로 [AppDatabase]를 생성합니다.
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? _openDefaultConnection());

  /// 단위 테스트용 인메모리 [QueryExecutor]를 주입받는 명명 생성자입니다.
  AppDatabase.forTesting(super.executor);

  @override
  int get schemaVersion => 5;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (migrator, from, to) async {
      if (from < 2) {
        await migrator.addColumn(
          studyProgressRecords,
          studyProgressRecords.isExcluded,
        );
      }
      if (from < 3) {
        await migrator.createTable(userPreferencesRecords);
        await migrator.createTable(dailyStudyLogs);
      }
      if (from < 4) {
        await migrator.createTable(userBookmarks);
      }
      if (from < 5) {
        await migrator.createTable(syncCheckpoints);
      }
    },
    beforeOpen: (details) async {
      // SQLite는 기본적으로 외래 키 제약이 꺼져 있으므로 명시 활성화
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  static QueryExecutor _openDefaultConnection() {
    return driftDatabase(
      name: 'k_voca_3000_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }
}
