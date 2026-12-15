import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository.dart';
import 'package:k_voca_3000/data/services/remote/network_status_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/use_cases/auto_sync_coordinator.dart';
import 'package:k_voca_3000/domain/use_cases/sync_user_data_use_case.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:mocktail/mocktail.dart';

final class _MockAuthService extends Mock implements AuthService {}

final class _MockNetworkStatusService extends Mock
    implements NetworkStatusService {}

final class _MockStudyProgressRepository extends Mock
    implements StudyProgressRepository {}

final class _MockGrammarRepository extends Mock implements GrammarRepository {}

final class _MockUserActivityRepository extends Mock
    implements UserActivityRepository {}

final class _MockBookmarkRepository extends Mock
    implements BookmarkRepository {}

final class _MockSyncService extends Mock implements SyncService {}

void main() {
  const signedInUser = AuthUser(
    userId: 'user-1',
    email: 'student@example.com',
    providerLabel: 'Google',
  );

  final now = DateTime.utc(2026, 12, 5, 4, 0);
  final dirtyProgress = StudyProgress.initial(
    wordId: 'w_apple',
    now: now,
  ).copyWith(isDirty: true);

  late _MockAuthService authService;
  late _MockNetworkStatusService networkStatusService;
  late _MockStudyProgressRepository studyProgressRepository;
  late _MockGrammarRepository grammarRepository;
  late _MockUserActivityRepository userActivityRepository;
  late _MockBookmarkRepository bookmarkRepository;
  late _MockSyncService syncService;
  late SyncUserDataUseCase syncUserDataUseCase;

  setUpAll(() {
    registerFallbackValue(UserPreferences.defaults(now: now));
  });

  setUp(() {
    authService = _MockAuthService();
    networkStatusService = _MockNetworkStatusService();
    studyProgressRepository = _MockStudyProgressRepository();
    grammarRepository = _MockGrammarRepository();
    userActivityRepository = _MockUserActivityRepository();
    bookmarkRepository = _MockBookmarkRepository();
    syncService = _MockSyncService();

    syncUserDataUseCase = SyncUserDataUseCase(
      studyProgressRepository: studyProgressRepository,
      grammarRepository: grammarRepository,
      userActivityRepository: userActivityRepository,
      bookmarkRepository: bookmarkRepository,
      syncService: syncService,
    );

    when(() => authService.currentUser).thenReturn(signedInUser);
    when(() => networkStatusService.checkIsOnline()).thenAnswer(
      (_) async => true,
    );

    // 기본 로컬 상태: 단어 진도 1건 미동기화(isDirty = true)
    when(() => studyProgressRepository.getAllProgressMap()).thenAnswer(
      (_) async => Result.ok(<String, StudyProgress>{'w_apple': dirtyProgress}),
    );
    when(() => studyProgressRepository.getDirtyProgress()).thenAnswer(
      (_) async => Result.ok(<StudyProgress>[dirtyProgress]),
    );
    when(() => studyProgressRepository.markAsSynced(any())).thenAnswer(
      (_) async => const Result.ok(null),
    );
    when(() => grammarRepository.getAllAttemptsBySentenceId()).thenAnswer(
      (_) async => const Result.ok(<String, GrammarAttempt>{}),
    );
    when(() => grammarRepository.getDirtyAttempts()).thenAnswer(
      (_) async => const Result.ok(<GrammarAttempt>[]),
    );
    when(() => userActivityRepository.getPreferences()).thenAnswer(
      (_) async => Result.ok(UserPreferences.defaults(now: now)),
    );
    when(
      () => userActivityRepository.markPreferencesAsSynced(
        ifUpdatedAtOrBefore: any(named: 'ifUpdatedAtOrBefore'),
      ),
    ).thenAnswer((_) async => const Result.ok(null));
    when(() => userActivityRepository.getDailyLogsSince(any())).thenAnswer(
      (_) async => const Result.ok(<String, DailyStudyLog>{}),
    );
    when(() => userActivityRepository.getDirtyDailyLogs()).thenAnswer(
      (_) async => const Result.ok(<DailyStudyLog>[]),
    );
    when(() => userActivityRepository.getLastSyncedAt(any())).thenAnswer(
      (_) async => const Result.ok(null),
    );
    when(
      () => userActivityRepository.saveLastSyncedAt(
        userId: any(named: 'userId'),
        syncedAt: any(named: 'syncedAt'),
      ),
    ).thenAnswer((_) async => const Result.ok(null));
    when(() => bookmarkRepository.getAllBookmarksMap()).thenAnswer(
      (_) async => const Result.ok(<String, UserBookmark>{}),
    );
    when(() => bookmarkRepository.getDirtyBookmarks()).thenAnswer(
      (_) async => const Result.ok(<UserBookmark>[]),
    );

    // 기본 원격 응답
    when(
      () => syncService.pullStudyProgress(
        userId: any(named: 'userId'),
        updatedAfter: any(named: 'updatedAfter'),
      ),
    ).thenAnswer((_) async => const <StudyProgress>[]);
    when(
      () => syncService.pushStudyProgress(
        userId: any(named: 'userId'),
        dirtyRecords: any(named: 'dirtyRecords'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => syncService.pullGrammarAttempts(
        userId: any(named: 'userId'),
        updatedAfter: any(named: 'updatedAfter'),
      ),
    ).thenAnswer((_) async => const <GrammarAttempt>[]);
    when(
      () => syncService.pullUserPreferences(userId: any(named: 'userId')),
    ).thenAnswer((_) async => null);
    when(
      () => syncService.pushUserPreferences(
        userId: any(named: 'userId'),
        preferences: any(named: 'preferences'),
      ),
    ).thenAnswer((_) async {});
    when(
      () => syncService.pullDailyLogs(
        userId: any(named: 'userId'),
        updatedAfter: any(named: 'updatedAfter'),
      ),
    ).thenAnswer((_) async => const <DailyStudyLog>[]);
    when(
      () => syncService.pullBookmarks(
        userId: any(named: 'userId'),
        updatedAfter: any(named: 'updatedAfter'),
      ),
    ).thenAnswer((_) async => const <UserBookmark>[]);
  });

  group('AutoSyncCoordinator', () {
    test('앱 시작 시 로그인·온라인 상태면 로컬 변경이 없어도 Pull-First 동기화를 1회 실행한다', () async {
      when(() => studyProgressRepository.getDirtyProgress()).thenAnswer(
        (_) async => const Result.ok(<StudyProgress>[]),
      );
      when(() => studyProgressRepository.getAllProgressMap()).thenAnswer(
        (_) async => const Result.ok(<String, StudyProgress>{}),
      );

      SyncSummary? completedSummary;
      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
        onSyncCompleted: (summary) => completedSummary = summary,
      );
      addTearDown(coordinator.dispose);

      final result = await coordinator.syncOnAppStart();

      expect(result, isNotNull);
      expect(completedSummary, equals(result));
      verify(() => syncService.pullStudyProgress(userId: 'user-1')).called(1);
    });

    test('로컬 미동기화 변경(isDirty)이 없으면 syncIfPending은 Firestore를 호출하지 않는다', () async {
      when(() => studyProgressRepository.getDirtyProgress()).thenAnswer(
        (_) async => const Result.ok(<StudyProgress>[]),
      );

      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
      );
      addTearDown(coordinator.dispose);

      final result = await coordinator.syncIfPending();

      expect(result, isNull);
      verifyNever(
        () => syncService.pullStudyProgress(userId: any(named: 'userId')),
      );
    });

    test('로컬 미동기화 변경이 있으면 syncIfPending이 즉시 1회 백업을 수행한다', () async {
      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
      );
      addTearDown(coordinator.dispose);

      final result = await coordinator.syncIfPending();

      expect(result, isNotNull);
      expect(result!.pushedProgressCount, 1);
      verify(
        () => syncService.pushStudyProgress(
          userId: 'user-1',
          dirtyRecords: any(named: 'dirtyRecords'),
        ),
      ).called(1);
    });

    test('scheduleDebouncedBackup은 연속 호출 시 타이머를 리셋해 마지막 변경 후 1회만 백업한다', () async {
      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
        debounceDuration: const Duration(milliseconds: 40),
      );
      addTearDown(coordinator.dispose);

      coordinator.scheduleDebouncedBackup();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      coordinator.scheduleDebouncedBackup();
      await Future<void>.delayed(const Duration(milliseconds: 90));

      verify(() => syncService.pullStudyProgress(userId: 'user-1')).called(1);
    });

    test('오프라인·비로그인 상태이거나 동기화가 실패해도 예외 없이 조용히 건너뛴다', () async {
      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
      );
      addTearDown(coordinator.dispose);

      // 1) 비로그인
      when(() => authService.currentUser).thenReturn(null);
      expect(await coordinator.syncOnAppStart(), isNull);
      expect(await coordinator.syncIfPending(), isNull);

      // 2) 오프라인
      when(() => authService.currentUser).thenReturn(signedInUser);
      when(() => networkStatusService.checkIsOnline()).thenAnswer(
        (_) async => false,
      );
      expect(await coordinator.syncOnAppStart(), isNull);
      expect(await coordinator.syncIfPending(), isNull);

      // 3) 원격 오류 발생
      when(() => networkStatusService.checkIsOnline()).thenAnswer(
        (_) async => true,
      );
      when(
        () => syncService.pullStudyProgress(userId: any(named: 'userId')),
      ).thenThrow(Exception('network timeout'));
      expect(await coordinator.syncIfPending(), isNull);
    });

    test('동기화 실행 중 중복 호출되면 single-flight 가드로 건너뛴다', () async {
      final completer = Completer<List<StudyProgress>>();
      when(
        () => syncService.pullStudyProgress(userId: any(named: 'userId')),
      ).thenAnswer((_) => completer.future);

      final coordinator = AutoSyncCoordinator(
        authService: authService,
        networkStatusService: networkStatusService,
        syncUserDataUseCase: syncUserDataUseCase,
      );
      addTearDown(coordinator.dispose);

      final firstCall = coordinator.syncOnAppStart();
      await Future<void>.delayed(Duration.zero);
      expect(coordinator.isSyncing, isTrue);

      final duplicateCall = await coordinator.syncIfPending();
      expect(duplicateCall, isNull);

      completer.complete(const <StudyProgress>[]);
      expect(await firstCall, isNotNull);
      expect(coordinator.isSyncing, isFalse);
      verify(() => syncService.pullStudyProgress(userId: 'user-1')).called(1);
    });
  });
}
