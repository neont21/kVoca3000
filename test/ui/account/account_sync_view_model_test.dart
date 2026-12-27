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
  AppException? nextReauthError;
  AppException? nextRevokeError;
  bool reauthenticateCalled = false;
  bool revokeExternalTokenCalled = false;
  bool deleteCalled = false;
  bool signOutCalled = false;
  final List<String> eventLog = <String>[];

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
  Future<void> reauthenticate() async {
    reauthenticateCalled = true;
    eventLog.add('reauthenticate');
    if (nextReauthError != null) {
      throw nextReauthError!;
    }
  }

  @override
  Future<void> revokeExternalTokenIfNeeded() async {
    revokeExternalTokenCalled = true;
    eventLog.add('revokeExternalTokenIfNeeded');
    if (nextRevokeError != null) {
      throw nextRevokeError!;
    }
  }

  @override
  Future<void> deleteAccount() async {
    deleteCalled = true;
    eventLog.add('deleteAccount');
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
  List<String>? sharedEventLog;
  Completer<void>? pullBarrier;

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
    if (pullBarrier case final barrier?) {
      await barrier.future;
    }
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
    sharedEventLog?.add('deleteAllRemoteUserData');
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

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    final didSignIn = await notifier.signInWithGoogle();
    expect(didSignIn, isTrue);
    await notifier.waitForPendingInitialSync();

    final state = container.read(accountSyncViewModelProvider);
    expect(state.isSignedIn, isTrue);
    expect(state.user?.providerLabel, 'Google');
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, isNull);
    expect(syncService.pullProgressCallCount, 1);
    expect(state.lastSyncSummary?.pulledProgressCount, 1);
    expect(state.statusMessage, contains('1건을 동기화했습니다'));
  });

  test('소셜 로그인 직후 초기 동기화는 백그라운드로 실행되어 UI를 차단하지 않는다 (#13)', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final pullBarrier = Completer<void>();
    final syncService = _FakeSyncService()
      ..pullBarrier = pullBarrier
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
    final didSignIn = await notifier.signInWithGoogle();

    // 원격 Pull이 완료되지 않았더라도 로그인 메서드는 즉시 true를 반환해야 합니다.
    expect(didSignIn, isTrue);
    expect(pullBarrier.isCompleted, isFalse);

    final inFlightState = container.read(accountSyncViewModelProvider);
    expect(inFlightState.isSignedIn, isTrue);
    expect(inFlightState.isBusy, isTrue);
    expect(inFlightState.lastSyncSummary, isNull);

    pullBarrier.complete();
    await notifier.waitForPendingInitialSync();

    final completedState = container.read(accountSyncViewModelProvider);
    expect(completedState.isBusy, isFalse);
    expect(completedState.lastSyncSummary?.pulledProgressCount, 1);
    expect(completedState.statusMessage, contains('1건을 동기화했습니다'));
  });

  test('Apple 로그인 성공 직후 자동으로 클라우드 동기화를 실행한다', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    final didSignIn = await notifier.signInWithApple();
    expect(didSignIn, isTrue);
    await notifier.waitForPendingInitialSync();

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
    await notifier.waitForPendingInitialSync();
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
    await notifier.waitForPendingInitialSync();
    await notifier.deleteAccount();
    expect(syncService.deleteAllUserDataCallCount, 1);
    expect(authService.deleteCalled, isTrue);
    expect(container.read(accountSyncViewModelProvider).isSignedIn, isFalse);
    expect(
      container.read(accountSyncViewModelProvider).statusMessage,
      contains('삭제되었습니다'),
    );
  });

  test('미동기화 기록이 남은 상태에서 동기화가 실패하면 로그아웃이 중단되고 강제 로그아웃으로 탈출할 수 있다 (#23)', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    await notifier.signInWithGoogle();
    await notifier.waitForPendingInitialSync();

    // 로컬에 미동기화(isDirty == true) 학습 진도 저장
    await container
        .read(studyProgressRepositoryProvider)
        .saveProgress(
          StudyProgress(
            wordId: 'w_0001',
            stability: 3.0,
            difficulty: 4.5,
            elapsedDays: 0,
            scheduledDays: 3,
            repetitions: 1,
            lapses: 0,
            state: FsrsState.review,
            dueAt: DateTime.utc(2026, 12, 20),
            updatedAt: DateTime.utc(2026, 12, 18),
            isDirty: true,
          ),
        );

    syncService.nextSyncError = const RemoteServiceException(
      userMessage: '네트워크 연결이 없습니다.',
    );
    await notifier.signOut();

    final blockedState = container.read(accountSyncViewModelProvider);
    expect(authService.signOutCalled, isFalse);
    expect(blockedState.isSignedIn, isTrue);
    expect(blockedState.canForceSignOut, isTrue);
    expect(blockedState.errorMessage, contains('강제 로그아웃'));

    // 사용자가 강제 로그아웃을 선택하면 동기화를 건너뛰고 즉시 로그아웃 및 로컬 초기화
    await notifier.signOut(force: true);
    final forcedState = container.read(accountSyncViewModelProvider);
    expect(authService.signOutCalled, isTrue);
    expect(forcedState.isSignedIn, isFalse);
    expect(forcedState.canForceSignOut, isFalse);
    expect(forcedState.statusMessage, contains('강제 로그아웃'));

    final progressAfterForce = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressAfterForce) {
      case Ok(:final value):
        expect(value, isEmpty);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
  });

  test('로컬에 미동기화 변경이 없으면 동기화가 실패해도 데이터 유실 없이 바로 로그아웃된다 (#23)', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService();

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    await notifier.signInWithGoogle();
    await notifier.waitForPendingInitialSync();

    syncService.nextSyncError = const RemoteServiceException(
      userMessage: '권한이 거부되었습니다. (permission-denied)',
    );
    await notifier.signOut();

    final state = container.read(accountSyncViewModelProvider);
    expect(authService.signOutCalled, isTrue);
    expect(state.isSignedIn, isFalse);
    expect(state.canForceSignOut, isFalse);
    expect(state.statusMessage, contains('바로 로그아웃했습니다'));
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

    final didSignIn = await container
        .read(accountSyncViewModelProvider.notifier)
        .signInWithGoogle();

    final state = container.read(accountSyncViewModelProvider);
    expect(didSignIn, isFalse);
    expect(state.isSignedIn, isFalse);
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, 'Google 로그인을 취소했습니다.');
    expect(syncService.pullProgressCallCount, 0);
  });

  test('계정 탈퇴 시 소셜 재인증 → Firestore 삭제 → Auth 계정 삭제 순으로 실행된다 (#15)', () async {
    final authService = _FakeAuthService();
    addTearDown(authService.dispose);
    final syncService = _FakeSyncService()
      ..sharedEventLog = authService.eventLog;

    final container = await _createTestContainer(
      authService: authService,
      syncService: syncService,
    );

    final notifier = container.read(accountSyncViewModelProvider.notifier);
    await notifier.signInWithGoogle();
    await notifier.waitForPendingInitialSync();
    await notifier.deleteAccount();

    expect(authService.eventLog, const <String>[
      'reauthenticate',
      'revokeExternalTokenIfNeeded',
      'deleteAllRemoteUserData',
      'deleteAccount',
    ]);
    expect(container.read(accountSyncViewModelProvider).isSignedIn, isFalse);
  });

  test('Apple 토큰 폐기(/auth/revoke)가 실패하면 Firestore와 로컬 데이터가 보존된다 (#22)', () async {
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
    await notifier.signInWithApple();
    await notifier.waitForPendingInitialSync();

    authService.nextRevokeError = const RemoteServiceException(
      userMessage: 'Apple 계정 연결 해제 중 오류가 발생했습니다. 잠시 후 다시 시도해 주세요.',
    );
    await notifier.deleteAccount();

    final state = container.read(accountSyncViewModelProvider);
    expect(authService.reauthenticateCalled, isTrue);
    expect(authService.revokeExternalTokenCalled, isTrue);
    expect(syncService.deleteAllUserDataCallCount, 0);
    expect(authService.deleteCalled, isFalse);
    expect(state.isSignedIn, isTrue);
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, contains('Apple 계정 연결 해제'));

    final progressAfterAbort = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressAfterAbort) {
      case Ok(:final value):
        expect(value, hasLength(1));
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
  });

  test('계정 탈퇴 중 소셜 재인증이 취소·실패하면 Firestore와 로컬 데이터가 보존된다 (#15)', () async {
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
    await notifier.waitForPendingInitialSync();

    authService.nextReauthError = const RemoteServiceException(
      userMessage: '본인 확인(Google 재인증)이 취소되었습니다.',
    );
    await notifier.deleteAccount();

    final state = container.read(accountSyncViewModelProvider);
    expect(authService.reauthenticateCalled, isTrue);
    expect(syncService.deleteAllUserDataCallCount, 0);
    expect(authService.deleteCalled, isFalse);
    expect(state.isSignedIn, isTrue);
    expect(state.isBusy, isFalse);
    expect(state.errorMessage, '본인 확인(Google 재인증)이 취소되었습니다.');

    // 로컬 학습 진도도 그대로 보존되어야 합니다.
    final progressAfterAbort = await container
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    switch (progressAfterAbort) {
      case Ok(:final value):
        expect(value, hasLength(1));
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
  });
}
