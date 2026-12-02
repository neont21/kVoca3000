import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

final class _FakeSyncService implements SyncService {
  final List<StudyProgress> pushedProgress = <StudyProgress>[];
  final List<GrammarAttempt> pushedAttempts = <GrammarAttempt>[];
  final List<DailyStudyLog> pushedLogs = <DailyStudyLog>[];
  UserPreferences? pushedPreferences;

  List<StudyProgress> remoteProgress = const <StudyProgress>[];
  List<GrammarAttempt> remoteAttempts = const <GrammarAttempt>[];
  UserPreferences? remotePreferences;
  List<DailyStudyLog> remoteLogs = const <DailyStudyLog>[];

  @override
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  }) async {
    pushedProgress.addAll(dirtyRecords);
  }

  @override
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
  }) async => remoteProgress;

  @override
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  }) async {
    pushedAttempts.addAll(dirtyAttempts);
  }

  @override
  Future<List<GrammarAttempt>> pullGrammarAttempts({
    required String userId,
  }) async => remoteAttempts;

  @override
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  }) async {
    pushedPreferences = preferences;
  }

  @override
  Future<UserPreferences?> pullUserPreferences({
    required String userId,
  }) async => remotePreferences;

  @override
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  }) async {
    pushedLogs.addAll(dirtyLogs);
  }

  @override
  Future<List<DailyStudyLog>> pullDailyLogs({required String userId}) async =>
      remoteLogs;
}

void main() {
  test('SyncUserDataUseCase가 LWW 병합 및 일별 학습 기록 최댓값 병합을 정확히 수행한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 2),
        wordCount: 2,
        sentenceCount: 1,
        sha256: 'sha',
      ),
      words: const <Word>[
        Word(id: 'w_0001', headword: 'apple', level: WordLevel.elementary),
        Word(id: 'w_0002', headword: 'book', level: WordLevel.elementary),
      ],
      sentences: const <GrammarSentence>[
        GrammarSentence(
          id: 's_0001',
          englishText: 'She reads a book.',
          koreanTranslation: '그녀는 책을 읽는다.',
          grammarCategory: GrammarCategory.tensesAndModals,
          curriculumFormId: 1,
          curriculumFormName: 'Simple Present',
          recommendedSchoolLevel: SchoolLevel.middle,
        ),
      ],
    );

    final fakeSync = _FakeSyncService();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final older = DateTime.utc(2026, 12, 1, 10, 0);
    final newer = DateTime.utc(2026, 12, 2, 10, 0);

    // 1. 로컬 데이터 준비 (w_0001: 최신 dirty, w_0002: 구버전, s_0001: dirty, 일별 기록: 단어 12·구문 1)
    final progressRepo = container.read(studyProgressRepositoryProvider);
    await progressRepo.saveProgress(
      StudyProgress(
        wordId: 'w_0001',
        stability: 5.0,
        difficulty: 4.0,
        elapsedDays: 1,
        scheduledDays: 5,
        repetitions: 2,
        lapses: 0,
        state: FsrsState.review,
        dueAt: newer,
        lastReviewedAt: newer,
        updatedAt: newer,
        isExcluded: true,
      ),
    );
    await progressRepo.saveProgress(
      StudyProgress(
        wordId: 'w_0002',
        stability: 1.0,
        difficulty: 5.0,
        elapsedDays: 0,
        scheduledDays: 1,
        repetitions: 1,
        lapses: 0,
        state: FsrsState.learning,
        dueAt: older,
        lastReviewedAt: older,
        updatedAt: older,
      ),
    );

    final grammarRepo = container.read(grammarRepositoryProvider);
    await grammarRepo.saveAttempt(
      GrammarAttempt(
        sentenceId: 's_0001',
        isCorrect: true,
        wrongCount: 1,
        lastAttemptedAt: newer,
        updatedAt: newer,
      ),
    );

    final activityRepo = container.read(userActivityRepositoryProvider);
    await activityRepo.saveDailyLog(
      DailyStudyLog(
        dateKey: '2026-12-02',
        vocabCount: 12,
        grammarCount: 1,
        updatedAt: older,
      ),
    );

    // 2. 원격 데이터 구성 (w_0002가 로컬보다 최신, preferences가 최신, 일별 기록: 단어 8·구문 3)
    fakeSync.remoteProgress = <StudyProgress>[
      StudyProgress(
        wordId: 'w_0002',
        stability: 9.0,
        difficulty: 3.5,
        elapsedDays: 2,
        scheduledDays: 10,
        repetitions: 3,
        lapses: 0,
        state: FsrsState.review,
        dueAt: newer,
        lastReviewedAt: newer,
        updatedAt: newer,
        isDirty: false,
      ),
    ];
    fakeSync.remotePreferences = UserPreferences(
      selectedWordLevels: const <WordLevel>[WordLevel.highSchool],
      hideMasteredWords: true,
      selectedGrammarCategories: const <GrammarCategory>[
        GrammarCategory.nonFiniteVerbs,
      ],
      updatedAt: newer,
      isDirty: false,
    );
    fakeSync.remoteLogs = <DailyStudyLog>[
      DailyStudyLog(
        dateKey: '2026-12-02',
        vocabCount: 8,
        grammarCount: 3,
        updatedAt: newer,
        isDirty: false,
      ),
    ];

    // 3. 양방향 동기화 실행
    final result = await container
        .read(syncUserDataUseCaseProvider)
        .execute(userId: 'uid_test');
    switch (result) {
      case Ok(:final value):
        expect(value.pushedProgressCount, 2);
        expect(value.pulledProgressCount, 1);
        expect(value.pushedAttemptCount, 1);
        expect(value.pulledLogCount, 1);
        expect(value.pushedLogCount, 1);
      case Error(:final error):
        fail('동기화 실패: $error');
    }

    // 4. LWW 및 max 병합 결과 검증
    final w2Result = await progressRepo.getProgressByWordId('w_0002');
    switch (w2Result) {
      case Ok(:final value):
        expect(value?.repetitions, 3);
        expect(value?.isDirty, isFalse);
      case Error(:final error):
        fail('조회 실패: $error');
    }

    final prefsResult = await activityRepo.getPreferences();
    switch (prefsResult) {
      case Ok(:final value):
        expect(value.selectedWordLevels, const <WordLevel>[WordLevel.highSchool]);
        expect(value.hideMasteredWords, isTrue);
      case Error(:final error):
        fail('옵션 조회 실패: $error');
    }

    final logsResult = await activityRepo.getDailyLogsSince('2026-12-01');
    switch (logsResult) {
      case Ok(:final value):
        final merged = value['2026-12-02']!;
        // 단어 max(12, 8) = 12, 구문 max(1, 3) = 3, 병합 결과 원격 재업로드 후 clean
        expect(merged.vocabCount, 12);
        expect(merged.grammarCount, 3);
        expect(merged.isDirty, isFalse);
      case Error(:final error):
        fail('일별 로그 조회 실패: $error');
    }
    expect(fakeSync.pushedLogs.single.vocabCount, 12);
    expect(fakeSync.pushedLogs.single.grammarCount, 3);
  });
}
