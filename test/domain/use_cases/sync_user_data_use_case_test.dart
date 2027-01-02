import 'dart:async';

import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/remote/firestore_sync_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';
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

  /// 증분 Pull 시 전달된 `updatedAfter` 워터마크 기록입니다.
  final List<DateTime?> requestedProgressUpdatedAfter = <DateTime?>[];
  final List<DateTime?> requestedAttemptsUpdatedAfter = <DateTime?>[];
  final List<DateTime?> requestedLogsUpdatedAfter = <DateTime?>[];
  final List<DateTime?> requestedBookmarksUpdatedAfter = <DateTime?>[];

  /// 테스트에서 원격 Pull 실패 시나리오를 시뮬레이션할 때 사용합니다.
  Exception? pullFailureToThrow;

  /// Push 진행 중 로컬 동시 쓰기를 주입하기 위한 선택적 콜백입니다.
  Future<void> Function(List<StudyProgress> dirtyRecords)? onPushStudyProgress;

  /// 동시 `execute()` 호출이 실제로 직렬화되는지 관찰하기 위한 선택적 콜백입니다.
  Future<void> Function()? onPullStudyProgress;

  Future<void> _awaitPullBarrierIfEnabled() async {
    final failure = pullFailureToThrow;
    if (failure != null) {
      throw failure;
    }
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
    if (onPushStudyProgress != null) {
      await onPushStudyProgress!(dirtyRecords);
    }
    pushedProgress.addAll(dirtyRecords);
  }

  @override
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    requestedProgressUpdatedAfter.add(updatedAfter);
    if (onPullStudyProgress != null) {
      await onPullStudyProgress!();
    }
    await _awaitPullBarrierIfEnabled();
    if (updatedAfter == null) {
      return remoteProgress;
    }
    return remoteProgress
        .where((record) => !record.updatedAt.isBefore(updatedAfter))
        .toList(growable: false);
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
    DateTime? updatedAfter,
  }) async {
    requestedAttemptsUpdatedAfter.add(updatedAfter);
    await _awaitPullBarrierIfEnabled();
    if (updatedAfter == null) {
      return remoteAttempts;
    }
    return remoteAttempts
        .where((attempt) => !attempt.updatedAt.isBefore(updatedAfter))
        .toList(growable: false);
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
  Future<List<DailyStudyLog>> pullDailyLogs({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    requestedLogsUpdatedAfter.add(updatedAfter);
    await _awaitPullBarrierIfEnabled();
    if (updatedAfter == null) {
      return remoteLogs;
    }
    return remoteLogs
        .where((log) => !log.updatedAt.isBefore(updatedAfter))
        .toList(growable: false);
  }

  @override
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  }) async {
    pushedBookmarks.addAll(dirtyBookmarks);
  }

  @override
  Future<List<UserBookmark>> pullBookmarks({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    requestedBookmarksUpdatedAfter.add(updatedAfter);
    await _awaitPullBarrierIfEnabled();
    if (updatedAfter == null) {
      return remoteBookmarks;
    }
    return remoteBookmarks
        .where((bookmark) => !bookmark.updatedAt.isBefore(updatedAfter))
        .toList(growable: false);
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

  test(
    '최초 동기화는 전체 Pull, 2회차는 5분 안전 버퍼 증분 Pull을 수행하며 로그아웃·실패 시 워터마크를 안전하게 관리한다',
    () async {
      final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
      addTearDown(testDatabase.close);

      final firstSyncTime = DateTime.utc(2026, 12, 13, 12, 0, 0);
      final secondSyncTime = DateTime.utc(2026, 12, 13, 13, 0, 0);
      var currentTime = firstSyncTime;

      await ContentSyncLocalService(
        contentSyncDao: testDatabase.contentSyncDao,
      ).applyBundle(
        manifest: BundleManifest(
          bundleId: 'test-delta',
          bundleVersion: 1,
          publishedAt: firstSyncTime,
          wordCount: 3,
          sentenceCount: 0,
          sha256: 'sha-delta',
        ),
        words: const <Word>[
          Word(id: 'w_old', headword: 'ancient', level: WordLevel.elementary),
          Word(id: 'w_skew', headword: 'clock', level: WordLevel.elementary),
          Word(id: 'w_new', headword: 'fresh', level: WordLevel.elementary),
        ],
        sentences: const <GrammarSentence>[],
      );

      final fakeSync = _FakeSyncService()
        ..remoteProgress = <StudyProgress>[
          StudyProgress(
            wordId: 'w_old',
            stability: 10.0,
            difficulty: 3.0,
            elapsedDays: 3,
            scheduledDays: 10,
            repetitions: 3,
            lapses: 0,
            state: FsrsState.review,
            dueAt: firstSyncTime,
            updatedAt: firstSyncTime.subtract(const Duration(hours: 2)),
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

      final useCase = SyncUserDataUseCase(
        studyProgressRepository: container.read(studyProgressRepositoryProvider),
        grammarRepository: container.read(grammarRepositoryProvider),
        userActivityRepository: container.read(userActivityRepositoryProvider),
        bookmarkRepository: container.read(bookmarkRepositoryProvider),
        syncService: fakeSync,
        clock: () => currentTime,
      );

      // 1) 최초 동기화: lastSyncedAt이 없으므로 updatedAfter == null (전체 Pull)
      final firstResult = await useCase.execute(userId: 'delta-user');
      switch (firstResult) {
        case Ok(:final value):
          expect(value.pulledProgressCount, 1);
        case Error(:final error):
          fail('최초 동기화 실패: $error');
      }
      expect(fakeSync.requestedProgressUpdatedAfter.single, isNull);
      expect(fakeSync.requestedAttemptsUpdatedAfter.single, isNull);
      expect(fakeSync.requestedLogsUpdatedAfter.single, isNull);
      expect(fakeSync.requestedBookmarksUpdatedAfter.single, isNull);

      // 2) 원격에 시계 오차 범위 내 문서(11:57)와 신규 문서(12:30) 추가 후 2회차 동기화
      currentTime = secondSyncTime;
      fakeSync.remoteProgress = <StudyProgress>[
        ...fakeSync.remoteProgress,
        StudyProgress(
          wordId: 'w_skew',
          stability: 5.0,
          difficulty: 4.0,
          elapsedDays: 1,
          scheduledDays: 5,
          repetitions: 1,
          lapses: 0,
          state: FsrsState.review,
          dueAt: secondSyncTime,
          // 12:00보다 3분 빠르지만 5분 안전 버퍼(11:55) 안에 포함됨
          updatedAt: firstSyncTime.subtract(const Duration(minutes: 3)),
          isDirty: false,
        ),
        StudyProgress(
          wordId: 'w_new',
          stability: 6.0,
          difficulty: 4.0,
          elapsedDays: 1,
          scheduledDays: 6,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: secondSyncTime,
          updatedAt: firstSyncTime.add(const Duration(minutes: 30)),
          isDirty: false,
        ),
      ];

      final secondResult = await useCase.execute(userId: 'delta-user');
      switch (secondResult) {
        case Ok(:final value):
          // w_old(10:00)는 필터링되어 제외되고, w_skew(11:57)와 w_new(12:30)만 수신됨
          expect(value.pulledProgressCount, 2);
        case Error(:final error):
          fail('2회차 증분 동기화 실패: $error');
      }
      final expectedBufferedCutoff = firstSyncTime.subtract(
        SyncUserDataUseCase.deltaSyncOverlapWindow,
      );
      expect(
        fakeSync.requestedProgressUpdatedAfter.last,
        expectedBufferedCutoff,
      );
      expect(
        fakeSync.requestedAttemptsUpdatedAfter.last,
        expectedBufferedCutoff,
      );
      expect(fakeSync.requestedLogsUpdatedAfter.last, expectedBufferedCutoff);
      expect(
        fakeSync.requestedBookmarksUpdatedAfter.last,
        expectedBufferedCutoff,
      );

      // 3) 실패한 동기화는 워터마크를 앞당기지 않음
      currentTime = secondSyncTime.add(const Duration(hours: 1));
      fakeSync.pullFailureToThrow = Exception('network timeout');
      final failedResult = await useCase.execute(userId: 'delta-user');
      expect(failedResult, isA<Error<SyncSummary>>());
      fakeSync.pullFailureToThrow = null;

      final storedCheckpointResult = await container
          .read(userActivityRepositoryProvider)
          .getLastSyncedAt(SyncUserDataUseCase.checkpointKeyForUser('delta-user'));
      switch (storedCheckpointResult) {
        case Ok(:final value):
          expect(value, secondSyncTime);
        case Error(:final error):
          fail('워터마크 조회 실패: $error');
      }

      // 4) 로그아웃(clearLocalUserData) 후 재로그인 시 워터마크가 초기화되어 전체 Pull 수행
      final clearResult = await useCase.clearLocalUserData();
      expect(clearResult, isA<Ok<void>>());

      final thirdResult = await useCase.execute(userId: 'delta-user');
      switch (thirdResult) {
        case Ok(:final value):
          expect(value.pulledProgressCount, 3);
        case Error(:final error):
          fail('로그아웃 후 재동기화 실패: $error');
      }
      expect(fakeSync.requestedProgressUpdatedAfter.last, isNull);
    },
  );

  test('원격 Push 도중 로컬에서 다시 수정된 레코드는 isDirty가 유지되어 다음 동기화에 업로드된다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final firstReviewAt = DateTime.utc(2026, 12, 15, 1, 0, 0);
    final concurrentReviewAt = DateTime.utc(2026, 12, 15, 1, 0, 5);

    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test-race',
        bundleVersion: 1,
        publishedAt: firstReviewAt,
        wordCount: 1,
        sentenceCount: 0,
        sha256: 'sha-race',
      ),
      words: const <Word>[
        Word(id: 'w_race', headword: 'race', level: WordLevel.elementary),
      ],
      sentences: const <GrammarSentence>[],
    );

    final fakeSync = _FakeSyncService();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final progressRepo = container.read(studyProgressRepositoryProvider);
    await progressRepo.saveProgress(
      StudyProgress(
        wordId: 'w_race',
        stability: 2.0,
        difficulty: 5.0,
        elapsedDays: 0,
        scheduledDays: 2,
        repetitions: 1,
        lapses: 0,
        state: FsrsState.learning,
        dueAt: firstReviewAt,
        lastReviewedAt: firstReviewAt,
        updatedAt: firstReviewAt,
        isDirty: true,
      ),
    );

    // 1차 동기화 Push 네트워크 I/O 도중 사용자가 같은 단어를 한 번 더 복습한 상황 시뮬레이션
    fakeSync.onPushStudyProgress = (dirtyRecords) async {
      await progressRepo.saveProgress(
        StudyProgress(
          wordId: 'w_race',
          stability: 6.0,
          difficulty: 4.5,
          elapsedDays: 0,
          scheduledDays: 6,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: concurrentReviewAt,
          lastReviewedAt: concurrentReviewAt,
          updatedAt: concurrentReviewAt,
          isDirty: true,
        ),
      );
    };

    final useCase = container.read(syncUserDataUseCaseProvider);
    final firstResult = await useCase.execute(userId: 'race-user');
    expect(firstResult, isA<Ok<SyncSummary>>());

    // Push 도중 갱신된 레코드(updatedAt > firstReviewAt)는 isDirty=true가 유지되어야 함
    final afterFirstSync = await progressRepo.getProgressByWordId('w_race');
    switch (afterFirstSync) {
      case Ok(:final value):
        expect(value?.repetitions, 2);
        expect(value?.isDirty, isTrue);
      case Error(:final error):
        fail('조회 실패: $error');
    }

    // 2차 동기화에서 누락 없이 repetitions=2 버전이 업로드되고 isDirty=false로 정리됨
    fakeSync.onPushStudyProgress = null;
    final secondResult = await useCase.execute(userId: 'race-user');
    switch (secondResult) {
      case Ok(:final value):
        expect(value.pushedProgressCount, 1);
      case Error(:final error):
        fail('2차 동기화 실패: $error');
    }
    expect(fakeSync.pushedProgress.last.repetitions, 2);
  });

  test('동시에 호출된 수동·자동 SyncUserDataUseCase.execute()는 중첩되지 않고 순차 직렬화된다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    var activeExecutions = 0;
    var maxConcurrentExecutions = 0;
    final firstPullStarted = Completer<void>();
    final releaseFirstPull = Completer<void>();
    var pullCount = 0;

    final fakeSync = _FakeSyncService()
      ..onPullStudyProgress = () async {
        pullCount += 1;
        activeExecutions += 1;
        if (activeExecutions > maxConcurrentExecutions) {
          maxConcurrentExecutions = activeExecutions;
        }
        if (pullCount == 1) {
          firstPullStarted.complete();
          await releaseFirstPull.future;
        }
        activeExecutions -= 1;
      };

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final useCase = container.read(syncUserDataUseCaseProvider);
    final firstFuture = useCase.execute(userId: 'serial-user');
    await firstPullStarted.future;

    // 첫 번째 동기화가 진행 중인 상태에서 두 번째 동기화를 즉시 호출
    final secondFuture = useCase.execute(userId: 'serial-user');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(pullCount, 1);

    releaseFirstPull.complete();
    final results = await Future.wait<Result<SyncSummary>>(<Future<Result<SyncSummary>>>[
      firstFuture,
      secondFuture,
    ]);

    expect(results[0], isA<Ok<SyncSummary>>());
    expect(results[1], isA<Ok<SyncSummary>>());
    expect(pullCount, 2);
    expect(maxConcurrentExecutions, 1);
  });

  test('FirestoreSyncService.formatIso8601Utc는 플랫폼 무관 27자 고정폭 UTC 문자열을 반환한다', () {
    final webLikeDateTime = DateTime.utc(2026, 12, 15, 1, 2, 3, 45);
    final mobileDateTime = DateTime.utc(2026, 12, 15, 1, 2, 3, 45, 1);

    final webFormatted = FirestoreSyncService.formatIso8601Utc(webLikeDateTime);
    final mobileFormatted = FirestoreSyncService.formatIso8601Utc(
      mobileDateTime,
    );

    expect(webFormatted, '2026-12-15T01:02:03.045000Z');
    expect(mobileFormatted, '2026-12-15T01:02:03.045001Z');
    expect(webFormatted.length, 27);
    expect(mobileFormatted.length, 27);
    expect(webFormatted.compareTo(mobileFormatted), lessThan(0));
  });

  test('원격 Pull 대기 중 로컬에서 발생한 신규 학습 기록이 오래된 원격 데이터로 덮어씌워지지 않는다 (#26)', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);
    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test-pull-race',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 20),
        sha256: 'hash-pull-race',
        wordCount: 1,
        sentenceCount: 0,
      ),
      words: const <Word>[
        Word(
          id: 'w_pull_race',
          headword: 'resilient',
          level: WordLevel.highSchool,
        ),
      ],
      sentences: const <GrammarSentence>[],
    );

    final olderRemoteAt = DateTime.utc(2026, 12, 20, 9, 0);
    final newerLocalAt = DateTime.utc(2026, 12, 20, 10, 0);

    final fakeSync = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_pull_race',
          stability: 2.0,
          difficulty: 5.0,
          elapsedDays: 0,
          scheduledDays: 2,
          repetitions: 1,
          lapses: 0,
          state: FsrsState.review,
          dueAt: olderRemoteAt.add(const Duration(days: 2)),
          updatedAt: olderRemoteAt,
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
    // 원격 Pull이 진행되는 동안 사용자가 같은 단어를 새로 학습한 상황을 시뮬레이션합니다.
    fakeSync.onPullStudyProgress = () async {
      await progressRepo.saveProgress(
        StudyProgress(
          wordId: 'w_pull_race',
          stability: 8.0,
          difficulty: 4.0,
          elapsedDays: 2,
          scheduledDays: 8,
          repetitions: 3,
          lapses: 0,
          state: FsrsState.review,
          dueAt: newerLocalAt.add(const Duration(days: 8)),
          updatedAt: newerLocalAt,
          isDirty: true,
        ),
      );
    };

    final useCase = container.read(syncUserDataUseCaseProvider);
    final result = await useCase.execute(userId: 'pull-race-user');
    switch (result) {
      case Ok(:final value):
        expect(value.pulledProgressCount, 0);
        expect(value.pushedProgressCount, 1);
      case Error(:final error):
        fail('동기화 실패: $error');
    }

    final savedResult = await progressRepo.getProgressByWordId('w_pull_race');
    switch (savedResult) {
      case Ok(:final value):
        expect(value?.repetitions, 3);
        expect(value?.updatedAt.toUtc(), newerLocalAt);
      case Error(:final error):
        fail('조회 실패: $error');
    }
  });

  test('진행 중인 동기화와 동시 호출된 clearLocalUserData는 큐로 직렬화되어 데이터가 되살아나지 않는다 (#26)', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);
    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test-clear-serial',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 20),
        sha256: 'hash-clear-serial',
        wordCount: 1,
        sentenceCount: 0,
      ),
      words: const <Word>[
        Word(
          id: 'w_clear',
          headword: 'clear',
          level: WordLevel.elementary,
        ),
      ],
      sentences: const <GrammarSentence>[],
    );

    final pullStarted = Completer<void>();
    final releasePull = Completer<void>();
    final fakeSync = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_clear',
          stability: 4.0,
          difficulty: 4.5,
          elapsedDays: 1,
          scheduledDays: 4,
          repetitions: 1,
          lapses: 0,
          state: FsrsState.review,
          dueAt: DateTime.utc(2026, 12, 25),
          updatedAt: DateTime.utc(2026, 12, 20),
          isDirty: false,
        ),
      ]
      ..onPullStudyProgress = () async {
        pullStarted.complete();
        await releasePull.future;
      };

    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(testDatabase),
        syncServiceProvider.overrideWithValue(fakeSync),
      ],
    );
    addTearDown(container.dispose);

    final useCase = container.read(syncUserDataUseCaseProvider);
    final syncFuture = useCase.execute(userId: 'clear-serial-user');
    await pullStarted.future;

    // 동기화 진행 중 강제 로그아웃으로 clearLocalUserData가 호출된 상황
    final clearFuture = useCase.clearLocalUserData();
    releasePull.complete();

    await Future.wait<Object>(<Future<Object>>[syncFuture, clearFuture]);

    final progressAfterClear = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressAfterClear) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('조회 실패: $error');
    }
  });

  test('로컬 isDirty 레코드와 원격 레코드의 updatedAt이 같아도 누락 없이 업로드된다 (#26)', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);
    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test-tie',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 20),
        sha256: 'hash-tie',
        wordCount: 1,
        sentenceCount: 0,
      ),
      words: const <Word>[
        Word(
          id: 'w_tie',
          headword: 'equal',
          level: WordLevel.common,
        ),
      ],
      sentences: const <GrammarSentence>[],
    );

    final sameTimestamp = DateTime.utc(2026, 12, 20, 12, 0, 0);
    final fakeSync = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_tie',
          stability: 3.0,
          difficulty: 5.0,
          elapsedDays: 0,
          scheduledDays: 3,
          repetitions: 1,
          lapses: 0,
          state: FsrsState.review,
          dueAt: sameTimestamp.add(const Duration(days: 3)),
          updatedAt: sameTimestamp,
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

    await container
        .read(studyProgressRepositoryProvider)
        .saveProgress(
          StudyProgress(
            wordId: 'w_tie',
            stability: 6.0,
            difficulty: 4.0,
            elapsedDays: 1,
            scheduledDays: 6,
            repetitions: 2,
            lapses: 0,
            state: FsrsState.review,
            dueAt: sameTimestamp.add(const Duration(days: 6)),
            updatedAt: sameTimestamp,
            isDirty: true,
          ),
        );

    final result = await container
        .read(syncUserDataUseCaseProvider)
        .execute(userId: 'tie-user');
    switch (result) {
      case Ok(:final value):
        expect(value.pushedProgressCount, 1);
      case Error(:final error):
        fail('동기화 실패: $error');
    }
    expect(fakeSync.pushedProgress.single.repetitions, 2);
  });
}
