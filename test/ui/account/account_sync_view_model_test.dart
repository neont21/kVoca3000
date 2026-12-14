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
import 'package:k_voca_3000/ui/account/view_models/account_sync_view_model.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 단위 테스트용 가짜 소셜 인증 서비스입니다.
final class _FakeAuthService implements AuthService {
  final StreamController<AuthUser?> _controller =
      StreamController<AuthUser?>.broadcast();

  AuthUser? _currentUser;
  AppException? nextError;
  bool deleteCalled = false;
  bool signOutCalled = false;

  @override
  AuthUser? get currentUser => _currentUser;

  @override
  Stream<AuthUser?> watchUser() => _controller.stream;

  @override
  Future<AuthUser> signInWithGoogle() async {
    if (nextError != null) {
      throw nextError!;
    }
    const user = AuthUser(
      userId: 'google-uid-1',
      email: 'learner@gmail.com',
      displayName: '학습자',
      providerLabel: 'Google',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<AuthUser> signInWithApple() async {
    if (nextError != null) {
      throw nextError!;
    }
    const user = AuthUser(
      userId: 'apple-uid-1',
      email: 'private@privaterelay.appleid.com',
      providerLabel: 'Apple',
    );
    _currentUser = user;
    _controller.add(user);
    return user;
  }

  @override
  Future<void> signOut() async {
    signOutCalled = true;
    _currentUser = null;
    _controller.add(null);
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalled = true;
    _currentUser = null;
    _controller.add(null);
  }

  Future<void> dispose() => _controller.close();
}

/// 단위 테스트용 가짜 클라우드 동기화 서비스입니다.
final class _FakeSyncService implements SyncService {
  int pullProgressCallCount = 0;
  int deleteAllUserDataCallCount = 0;
  List<StudyProgress> remoteProgress = const <StudyProgress>[];
  AppException? nextSyncError;

  @override
  Future<void> pushStudyProgress({
    required String userId,
    required List<StudyProgress> dirtyRecords,
  }) async {
    if (nextSyncError != null) {
      throw nextSyncError!;
    }
  }

  @override
  Future<List<StudyProgress>> pullStudyProgress({
    required String userId,
    DateTime? updatedAfter,
  }) async {
    pullProgressCallCount += 1;
    if (nextSyncError != null) {
      throw nextSyncError!;
    }
    return remoteProgress;
  }

  @override
  Future<void> pushGrammarAttempts({
    required String userId,
    required List<GrammarAttempt> dirtyAttempts,
  }) async {}

  @override
  Future<List<GrammarAttempt>> pullGrammarAttempts({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <GrammarAttempt>[];

  @override
  Future<void> pushUserPreferences({
    required String userId,
    required UserPreferences preferences,
  }) async {}

  @override
  Future<UserPreferences?> pullUserPreferences({
    required String userId,
  }) async => null;

  @override
  Future<void> pushDailyLogs({
    required String userId,
    required List<DailyStudyLog> dirtyLogs,
  }) async {}

  @override
  Future<List<DailyStudyLog>> pullDailyLogs({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <DailyStudyLog>[];

  @override
  Future<void> pushBookmarks({
    required String userId,
    required List<UserBookmark> dirtyBookmarks,
  }) async {}

  @override
  Future<List<UserBookmark>> pullBookmarks({
    required String userId,
    DateTime? updatedAfter,
  }) async => const <UserBookmark>[];

  @override
  Future<void> deleteAllUserData({required String userId}) async {
    deleteAllUserDataCallCount += 1;
    if (nextSyncError != null) {
      throw nextSyncError!;
    }
  }
}

Future<ProviderContainer> _createTestContainer({
  required _FakeAuthService authService,
  required _FakeSyncService syncService,
}) async {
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

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(testDatabase),
      authServiceProvider.overrideWithValue(authService),
      syncServiceProvider.overrideWithValue(syncService),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('Google 로그인 성공 직후 자동으로 양방향 클라우드 동기화를 실행한다', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_0001',
          stability: 5.0,
          difficulty: 4.0,
          elapsedDays: 3,
          scheduledDays: 8,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: DateTime.utc(2026, 12, 10),
          updatedAt: DateTime.utc(2026, 12, 2),
          isDirty: false,
        ),
      ];

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    await container
        .read(accountSyncViewModelProvider.notifier)
        .signInWithGoogle();

    final state = container.read(accountSyncViewModelProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.user?.providerLabel, 'Google');
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, isNull);
    expect(syncService.pullProgressCallCount, 1);
    expect(state.lastSyncSummary?.pulledProgressCount, 1);
    expect(state.statusMessage, contains('1건을 동기화했습니다'));
  });

  test('Apple 로그인 성공 직후 자동으로 클라우드 동기화를 실행한다', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    await container
        .read(accountSyncViewModelProvider.notifier)
        .signInWithApple();

    final state = container.read(accountSyncViewModelProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.user?.providerLabel, 'Apple');
    expect(syncService.pullProgressCallCount, 1);
    expect(state.statusMessage, '계정이 성공적으로 연동되었습니다.');

    await container.read(accountSyncViewModelProvider.notifier).syncNow();
    expect(
      container.read(accountSyncViewModelProvider).statusMessage,
      '이미 최신 상태입니다.',
    );

    container.read(accountSyncViewModelProvider.notifier).clearFeedback();
    final clearedState = container.read(accountSyncViewModelProvider);
    expect(clearedState.statusMessage, isNull);
    expect(clearedState.errorMessage, isNull);
    expect(clearedState.isSignedIn, isTrue);
  });

  test('로그아웃 시 동기화 후 로컬 사용자 데이터를 초기화하고, 탈퇴 시 원격·로컬 데이터를 모두 삭제한다', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService()
      ..remoteProgress = <StudyProgress>[
        StudyProgress(
          wordId: 'w_0001',
          stability: 5.0,
          difficulty: 4.0,
          elapsedDays: 3,
          scheduledDays: 8,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: DateTime.utc(2026, 12, 10),
          updatedAt: DateTime.utc(2026, 12, 2),
          isDirty: false,
        ),
      ];

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    await notifier.signInWithGoogle();
    expect(container.read(accountSyncViewModelProvider).isSignedIn, isTrue);

    await notifier.signOut();
    expect(authService.signOutCalled, isTrue);
    expect(container.read(accountSyncViewModelProvider).isSignedIn, isFalse);
    expect(
      container.read(accountSyncViewModelProvider).statusMessage,
      contains('로그아웃했습니다'),
    );
    // 로그아웃 후 로컬 학습 진도는 초기화되지만 정적 단어 번들은 유지되어야 합니다.
    final progressAfterSignOut = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressAfterSignOut) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
    final wordsAfterSignOut = await container
        .read(vocabRepositoryProvider)
        .getWordsByLevels(const <WordLevel>{WordLevel.elementary});
    switch (wordsAfterSignOut) {
      case Ok(:final value):
        expect(value, hasLength(1));
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }

    await notifier.signInWithApple();
    await notifier.deleteAccount();
    expect(syncService.deleteAllUserDataCallCount, 1);
    expect(authService.deleteCalled, isTrue);
    expect(container.read(accountSyncViewModelProvider).isSignedIn, isFalse);
    expect(
      container.read(accountSyncViewModelProvider).statusMessage,
      contains('삭제되었습니다'),
    );
  });

  test('오프라인(동기화 실패) 상태에서는 로그아웃이 차단되고 계정이 유지된다', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    await notifier.signInWithGoogle();

    syncService.nextSyncError = const RemoteServiceException(
      userMessage: '네트워크 연결이 없습니다.',
    );
    await notifier.signOut();

    final state = container.read(accountSyncViewModelProvider);
    expect(authService.signOutCalled, isFalse);
    expect(state.isSignedIn, isTrue);
    expect(state.errorMessage, contains('인터넷에 연결된 상태에서만'));
  });

  test('소셜 로그인 실패 시 AppException의 사용자 메시지를 오류 상태에 노출한다', () async {
    final authService = _FakeAuthService()
      ..nextError = const RemoteServiceException(
        userMessage: 'Google 로그인을 취소했습니다.',
      );
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    await container
        .read(accountSyncViewModelProvider.notifier)
        .signInWithGoogle();

    final state = container.read(accountSyncViewModelProvider);
    expect(state.isSignedIn, isFalse);
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, 'Google 로그인을 취소했습니다.');
    expect(syncService.pullProgressCallCount, 0);
  });
}
