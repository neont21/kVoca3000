import 'dart:async';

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
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

final class _FakeSyncService implements SyncService {
  final List<StudyProgress> pushedProgress = <StudyProgress>[];
  final List<GrammarAttempt> pushedAttempts = <GrammarAttempt>[];
  final List<DailyStudyLog> pushedLogs = <DailyStudyLog>[];
  final List<UserBookmark> pushedBookmarks = <UserBookmark>[];
  UserPreferences? pushedPreferences;

  List<StudyProgress> remoteProgress = const <StudyProgress>[];
  List<GrammarAttempt> remoteAttempts = const <GrammarAttempt>[];
  UserPreferences? remotePreferences;
  List<DailyStudyLog> remoteLogs = const <DailyStudyLog>[];
  List<UserBookmark> remoteBookmarks = const <UserBookmark>[];

  /// 5개 원격 Pull이 동시에 시작되는지 검증하기 위한 선택적 동기화 배리어입니다.
  Completer<void>? pullConcurrencyBarrier;
  int startedPullCount = 0;

  Future<void> _awaitPullBarrierIfEnabled() async {
    final barrier = pullConcurrencyBarrier;
    if (barrier == null) {
      return;
    }
    startedPullCount += 1;
    if (startedPullCount == 5 && !barrier.isCompleted) {
      barrier.complete();
    }
    await barrier.future;
  }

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
  }) async {
    await _awaitPullBarrierIfEnabled();
    return remoteProgress;
  }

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
  }) async {
    await _awaitPullBarrierIfEnabled();
    return remoteAttempts;
  }

  @override
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  }) async {
    pushedPreferences = preferences;
  }

  @override
  Future<UserPreferences?> pullUserPreferences({required String userId}) async {
    await _awaitPullBarrierIfEnabled();
    return remotePreferences;
  }

  @override
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  }) async {
    pushedLogs.addAll(dirtyLogs);
  }

  @override
  Future<List<DailyStudyLog>> pullDailyLogs({required String userId}) async {
    await _awaitPullBarrierIfEnabled();
    return remoteLogs;
  }

  @override
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  }) async {
    pushedBookmarks.addAll(dirtyBookmarks);
  }

  @override
  Future<List<UserBookmark>> pullBookmarks({required String userId}) async {
    await _awaitPullBarrierIfEnabled();
    return remoteBookmarks;
  }

  @override
  Future<void> deleteAllUserData({required String userId}) async {}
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
        // w_0002는 원격이 더 최신이므로 업로드 대상에서 제외되고 w_0001만 업로드됩니다.
        expect(value.pushedProgressCount, 1);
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

  test('오래된 로컬 미동기화(isDirty) 진도는 더 최신 원격 진도를 덮어쓰지 않고 원격 값으로 갱신된다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 2),
        wordCount: 1,
        sentenceCount: 0,
        sha256: 'sha',
      ),
      words: const <Word>[
        Word(id: 'w_0001', headword: 'apple', level: WordLevel.elementary),
      ],
      sentences: const <GrammarSentence>[],
    );

    final fakeSync = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_0001',
          stability: 12.0,
          difficulty: 3.0,
          elapsedDays: 5,
          scheduledDays: 14,
          repetitions: 5,
          lapses: 0,
          state: FsrsState.review,
          dueAt: DateTime.utc(2026, 12, 20),
          updatedAt: DateTime.utc(2026, 12, 2, 12),
          isDirty: false,
        ),
      ];

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final progressRepo = container.read(studyProgressRepositoryProvider);
    // 비회원 기기의 오래된(10시) isDirty=true 기록
    await progressRepo.saveProgress(
      StudyProgress(
        wordId: 'w_0001',
        stability: 1.0,
        difficulty: 6.0,
        elapsedDays: 0,
        scheduledDays: 1,
        repetitions: 1,
        lapses: 1,
        state: FsrsState.learning,
        dueAt: DateTime.utc(2026, 12, 3),
        updatedAt: DateTime.utc(2026, 12, 2, 10),
        isDirty: true,
      ),
    );

    final result = await container
        .read(syncUserDataUseCaseProvider)
        .execute(userId: 'user-1');
    switch (result) {
      case Ok(:final value):
        expect(value.pushedProgressCount, 0);
        expect(value.pulledProgressCount, 1);
      case Error(:final error):
        fail('동기화 실패: $error');
    }

    // 오래된 로컬 기록은 원격으로 업로드되지 않아야 하며, 로컬은 원격 최신값(reps=5)으로 갱신됩니다.
    expect(fakeSync.pushedProgress, isEmpty);
    final updated = await progressRepo.getProgressByWordId('w_0001');
    switch (updated) {
      case Ok(:final value):
        expect(value?.repetitions, 5);
        expect(value?.isDirty, isFalse);
      case Error(:final error):
        fail('조회 실패: $error');
    }
  });

  test('SyncUserDataUseCase가 단어·구문 북마크의 Tombstone LWW 병합을 정확히 수행한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final older = DateTime.utc(2026, 12, 2, 10);
    final newer = DateTime.utc(2026, 12, 2, 12);

    final fakeSync = _FakeSyncService()
      ..remoteBookmarks = <UserBookmark>[
        // 원격에서 더 최근에 해제된(Tombstone) 단어 북마크
        UserBookmark(
          itemType: BookmarkItemType.word,
          itemId: 'w_0001',
          isBookmarked: false,
          updatedAt: newer,
          isDirty: false,
        ),
        // 원격에만 존재하는 구문 북마크
        UserBookmark(
          itemType: BookmarkItemType.sentence,
          itemId: 's_0002',
          isBookmarked: true,
          updatedAt: newer,
          isDirty: false,
        ),
      ];

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final bookmarkRepo = container.read(bookmarkRepositoryProvider);
    // 로컬의 오래된(10시) 활성 단어 북마크 -> 원격의 12시 Tombstone으로 해제되어야 함
    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0001',
      isBookmarked: true,
      updatedAt: older,
    );
    // 로컬에만 새로 추가된 구문 북마크 -> 원격으로 업로드되어야 함
    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.sentence,
      itemId: 's_0001',
      isBookmarked: true,
      updatedAt: newer,
    );

    final result = await container
        .read(syncUserDataUseCaseProvider)
        .execute(userId: 'user-1');
    switch (result) {
      case Ok(:final value):
        expect(value.pushedBookmarkCount, 1);
        expect(value.pulledBookmarkCount, 2);
      case Error(:final error):
        fail('북마크 동기화 실패: $error');
    }

    expect(fakeSync.pushedBookmarks.single.bookmarkId, 'sentence_s_0001');

    final activeWords = await bookmarkRepo.getActiveIdsByType(
      BookmarkItemType.word,
    );
    switch (activeWords) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('단어 북마크 조회 실패: $error');
    }

    final activeSentences = await bookmarkRepo.getActiveIdsByType(
      BookmarkItemType.sentence,
    );
    switch (activeSentences) {
      case Ok(:final value):
        expect(value, const <String>{'s_0001', 's_0002'});
      case Error(:final error):
        fail('구문 북마크 조회 실패: $error');
    }
  });

  test('새 기기 대량 초기 동기화 시 5개 원격 Pull이 병렬 실행되고 배치 UPSERT로 일괄 저장된다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final baseTime = DateTime.utc(2026, 12, 10, 9, 0);
    const wordCount = 250;
    const sentenceCount = 50;
    const logCount = 60;
    const bookmarkCount = 100;

    // FK 제약을 만족하도록 정적 단어·구문 번들을 먼저 시드합니다.
    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test-bulk',
        bundleVersion: 1,
        publishedAt: baseTime,
        wordCount: wordCount,
        sentenceCount: sentenceCount,
        sha256: 'sha-bulk',
      ),
      words: List<Word>.generate(
        wordCount,
        (index) => Word(
          id: 'w_${index.toString().padLeft(4, '0')}',
          headword: 'word$index',
          level: WordLevel.elementary,
        ),
      ),
      sentences: List<GrammarSentence>.generate(
        sentenceCount,
        (index) => GrammarSentence(
          id: 's_${index.toString().padLeft(4, '0')}',
          englishText: 'Sample sentence $index.',
          koreanTranslation: '예문 $index.',
          grammarCategory: GrammarCategory.tensesAndModals,
          curriculumFormId: 1,
          curriculumFormName: 'Simple Present',
          recommendedSchoolLevel: SchoolLevel.middle,
        ),
      ),
    );

    final fakeSync = _FakeSyncService()
      ..pullConcurrencyBarrier = Completer<void>()
      ..remoteProgress = List<StudyProgress>.generate(
        wordCount,
        (index) => StudyProgress(
          wordId: 'w_${index.toString().padLeft(4, '0')}',
          stability: 4.5,
          difficulty: 4.0,
          elapsedDays: 1,
          scheduledDays: 4,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: baseTime,
          lastReviewedAt: baseTime,
          updatedAt: baseTime,
          isDirty: false,
        ),
      )
      ..remoteAttempts = List<GrammarAttempt>.generate(
        sentenceCount,
        (index) => GrammarAttempt(
          sentenceId: 's_${index.toString().padLeft(4, '0')}',
          isCorrect: index.isEven,
          wrongCount: index.isEven ? 0 : 1,
          lastAttemptedAt: baseTime,
          updatedAt: baseTime,
          isDirty: false,
        ),
      )
      ..remoteLogs = List<DailyStudyLog>.generate(
        logCount,
        (index) => DailyStudyLog(
          dateKey: DailyStudyLog.formatDateKey(
            baseTime.subtract(Duration(days: index)),
          ),
          vocabCount: 20,
          grammarCount: 5,
          updatedAt: baseTime,
          isDirty: false,
        ),
      )
      ..remoteBookmarks = List<UserBookmark>.generate(
        bookmarkCount,
        (index) => UserBookmark(
          itemType: index.isEven
              ? BookmarkItemType.word
              : BookmarkItemType.sentence,
          itemId: 'item_$index',
          isBookmarked: true,
          updatedAt: baseTime,
          isDirty: false,
        ),
      );

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    // 5개 Pull이 병렬로 시작되지 않으면 pullConcurrencyBarrier에서 타임아웃됩니다.
    final result = await container
        .read(syncUserDataUseCaseProvider)
        .execute(userId: 'new-device-user')
        .timeout(const Duration(seconds: 5));

    switch (result) {
      case Ok(:final value):
        expect(fakeSync.startedPullCount, 5);
        expect(value.pulledProgressCount, wordCount);
        expect(value.pulledAttemptCount, sentenceCount);
        expect(value.pulledLogCount, logCount);
        expect(value.pulledBookmarkCount, bookmarkCount);
      case Error(:final error):
        fail('대량 초기 동기화 실패: $error');
    }

    final progressMapResult = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressMapResult) {
      case Ok(:final value):
        expect(value.length, wordCount);
        expect(value.values.every((record) => !record.isDirty), isTrue);
      case Error(:final error):
        fail('단어 진도 조회 실패: $error');
    }

    final attemptsMapResult = await container
        .read(grammarRepositoryProvider)
        .getAllAttemptsBySentenceId();
    switch (attemptsMapResult) {
      case Ok(:final value):
        expect(value.length, sentenceCount);
      case Error(:final error):
        fail('구문 풀이 조회 실패: $error');
    }

    final logsMapResult = await container
        .read(userActivityRepositoryProvider)
        .getDailyLogsSince('2000-01-01');
    switch (logsMapResult) {
      case Ok(:final value):
        expect(value.length, logCount);
      case Error(:final error):
        fail('일별 로그 조회 실패: $error');
    }

    final bookmarksMapResult = await container
        .read(bookmarkRepositoryProvider)
        .getAllBookmarksMap();
    switch (bookmarksMapResult) {
      case Ok(:final value):
        expect(value.length, bookmarkCount);
      case Error(:final error):
        fail('북마크 조회 실패: $error');
    }
  });
}
