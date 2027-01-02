import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 양방향 클라우드 동기화 완료 후 반영 건수를 요약하는 불변 모델입니다.
@immutable
final class SyncSummary {
  /// [SyncSummary] 인스턴스를 생성합니다.
  const SyncSummary({
    required this.pushedProgressCount,
    required this.pulledProgressCount,
    required this.pushedAttemptCount,
    required this.pulledAttemptCount,
    required this.pushedLogCount,
    required this.pulledLogCount,
    this.pushedBookmarkCount = 0,
    this.pulledBookmarkCount = 0,
    required this.syncedAt,
  });

  /// 클라우드로 업로드한 단어 학습 진도 건수.
  final int pushedProgressCount;

  /// 클라우드에서 내려받아 로컬에 반영한 단어 학습 진도 건수.
  final int pulledProgressCount;

  /// 클라우드로 업로드한 구문 풀이 기록 건수.
  final int pushedAttemptCount;

  /// 클라우드에서 내려받아 로컬에 반영한 구문 풀이 기록 건수.
  final int pulledAttemptCount;

  /// 클라우드로 업로드한 일별 학습 기록 건수.
  final int pushedLogCount;

  /// 클라우드에서 내려받아 로컬에 병합한 일별 학습 기록 건수.
  final int pulledLogCount;

  /// 클라우드로 업로드한 단어·구문 북마크 건수.
  final int pushedBookmarkCount;

  /// 클라우드에서 내려받아 로컬에 반영한 단어·구문 북마크 건수.
  final int pulledBookmarkCount;

  /// 동기화 완료 시각 (UTC).
  final DateTime syncedAt;

  /// 총 업로드·다운로드 반영 건수 합계.
  int get totalSyncedRecords =>
      pushedProgressCount +
      pulledProgressCount +
      pushedAttemptCount +
      pulledAttemptCount +
      pushedLogCount +
      pulledLogCount +
      pushedBookmarkCount +
      pulledBookmarkCount;
}

/// 로컬 Drift DB와 Cloud Firestore 간 양방향 동기화를 조율하는 유스케이스입니다.
///
/// - **단어 진도(`StudyProgress`)·구문 풀이(`GrammarAttempt`)·학습 옵션(`UserPreferences`)·북마크(`UserBookmark`)**:
///   `updatedAt` 기준 **Pull 우선 Last-Write-Wins (LWW)** 정책으로 충돌을 해결합니다.
/// - **일별 학습 기록(`DailyStudyLog`)**:
///   여러 기기에서 같은 날 학습한 기록이 유실되지 않도록 항목별 최댓값(`max`)으로 병합합니다.
final class SyncUserDataUseCase {
  /// 로컬 Repository 4종과 원격 [SyncService]를 주입받아 생성합니다.
  ///
  /// [clock]은 단위 테스트에서 동기화 기준 시각과 5분 안전 버퍼를 결정적으로 검증하기 위한 선택 주입입니다.
  SyncUserDataUseCase({
    required this._studyProgressRepository,
    required this._grammarRepository,
    required this._userActivityRepository,
    required this._bookmarkRepository,
    required this._syncService,
    this._clock,
  });

  final StudyProgressRepository _studyProgressRepository;
  final GrammarRepository _grammarRepository;
  final UserActivityRepository _userActivityRepository;
  final BookmarkRepository _bookmarkRepository;
  final SyncService _syncService;
  final DateTime Function()? _clock;

  /// 수동 동기화(`AccountSyncViewModel`)와 백그라운드 자동 동기화(`AutoSyncCoordinator`)가
  /// 중첩 실행되지 않도록 FIFO 순서로 직렬화하는 실행 큐입니다.
  Future<void> _executionQueue = Future<void>.value();

  static const String _allHistoryMinDateKey = '2000-01-01';

  /// `serverSyncedAt` 기반 증분 Pull 커서 버전 접두어입니다.
  ///
  /// 기존 `updatedAt` 기반 체크포인트(`userId` 단독 키)와 네임스페이스를 분리해,
  /// 앱 업그레이드 직후 최초 1회 전체 Pull로 구문서를 안전하게 수집한 뒤 증분 Pull로 전환합니다.
  static const String _serverCursorPrefix = 'server_v1:';

  /// 다중 기기 간 시계 오차(Clock Skew)로 인한 증분 Pull 누락을 방지하기 위한 안전 버퍼입니다.
  static const Duration deltaSyncOverlapWindow = Duration(minutes: 5);

  DateTime _nowUtc() => (_clock?.call() ?? DateTime.now()).toUtc();

  /// [userId]에 대응하는 `serverSyncedAt` 증분 동기화 체크포인트 저장 키를 반환합니다.
  static String checkpointKeyForUser(String userId) =>
      '$_serverCursorPrefix$userId';

  /// 로컬 사용자 데이터 5개 테이블 중 클라우드에 미반영된 변경 사항(`isDirty`)이 존재하는지 확인합니다.
  ///
  /// 백그라운드 자동 백업 시 불필요한 Firestore 읽기를 방지하기 위해
  /// 하나라도 미동기화 레코드가 발견되면 즉시 `true`를 반환합니다.
  Future<Result<bool>> hasPendingLocalChanges() async {
    try {
      final dirtyProgressResult = await _studyProgressRepository
          .getDirtyProgress();
      switch (dirtyProgressResult) {
        case Ok(:final value):
          if (value.isNotEmpty) {
            return const Result.ok(true);
          }
        case Error(:final error):
          throw error;
      }

      final dirtyAttemptsResult = await _grammarRepository.getDirtyAttempts();
      switch (dirtyAttemptsResult) {
        case Ok(:final value):
          if (value.isNotEmpty) {
            return const Result.ok(true);
          }
        case Error(:final error):
          throw error;
      }

      final preferencesResult = await _userActivityRepository.getPreferences();
      switch (preferencesResult) {
        case Ok(:final value):
          if (value.isDirty) {
            return const Result.ok(true);
          }
        case Error(:final error):
          throw error;
      }

      final dirtyLogsResult = await _userActivityRepository.getDirtyDailyLogs();
      switch (dirtyLogsResult) {
        case Ok(:final value):
          if (value.isNotEmpty) {
            return const Result.ok(true);
          }
        case Error(:final error):
          throw error;
      }

      final dirtyBookmarksResult = await _bookmarkRepository
          .getDirtyBookmarks();
      switch (dirtyBookmarksResult) {
        case Ok(:final value):
          if (value.isNotEmpty) {
            return const Result.ok(true);
          }
        case Error(:final error):
          throw error;
      }

      return const Result.ok(false);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  /// 인증된 사용자 [userId]의 전체 학습 데이터(진도·구문·옵션·일일 기록·북마크)를 양방향 동기화합니다.
  ///
  /// 동시 호출 시 내부 실행 큐([_executionQueue])로 직렬화하여 수동·자동 동기화 경합을 방지합니다.
  ///
  /// 1. **워터마크 조회 및 병렬 Pull/로컬 읽기**: 마지막 동기화 시각(`lastSyncedAt`)이 존재하면
  ///    5분 안전 버퍼([deltaSyncOverlapWindow])를 적용해 변경분만 증분 Pull하며,
  ///    네트워크 대기 시간 동안 로컬 5개 테이블 조회를 병렬로 중첩 실행합니다.
  /// 2. **로컬 배치 병합**: 테이블별 Pull 반영분을 단일 Drift `batch` 트랜잭션으로 일괄 UPSERT합니다.
  /// 3. **원격 병렬 Push**: 업로드 대상이 있는 컬렉션만 `Future.wait`로 동시 업로드합니다.
  /// 4. **상태 확정**: 낙관적 동시성 조건(`updatedAt <= pushedUpdatedAt`)으로 `isDirty`를 해제하고
  ///    동기화 시작 시각을 새 워터마크로 저장합니다.
  Future<Result<SyncSummary>> execute({required String userId}) {
    return _enqueueSerialized(() => _executeUnlocked(userId: userId));
  }

  Future<T> _enqueueSerialized<T>(Future<T> Function() action) {
    final previous = _executionQueue;
    final completer = Completer<void>();
    _executionQueue = completer.future;

    return _runSerialized(
      previous: previous,
      completer: completer,
      action: action,
    );
  }

  Future<T> _runSerialized<T>({
    required Future<void> previous,
    required Completer<void> completer,
    required Future<T> Function() action,
  }) async {
    try {
      await previous;
    } on Object {
      // 이전 동기화가 예외로 종료되었더라도 다음 대기 요청은 정상 진행합니다.
    }
    try {
      return await action();
    } finally {
      if (!completer.isCompleted) {
        completer.complete();
      }
    }
  }

  Future<Result<SyncSummary>> _executeUnlocked({required String userId}) async {
    try {
      final syncStartedAt = _nowUtc();
      final checkpointKey = checkpointKeyForUser(userId);
      final lastSyncedResult = await _userActivityRepository.getLastSyncedAt(
        checkpointKey,
      );
      final lastSyncedAt = switch (lastSyncedResult) {
        Ok(:final value) => value,
        Error(:final error) => throw error,
      };
      final pullUpdatedAfter = lastSyncedAt?.subtract(deltaSyncOverlapWindow);

      // 1단계: 5개 원격 컬렉션 동시 Pull
      late final List<StudyProgress> remoteProgress;
      late final List<GrammarAttempt> remoteAttempts;
      late final UserPreferences? remotePreferences;
      late final List<DailyStudyLog> remoteLogs;
      late final List<UserBookmark> remoteBookmarks;

      await Future.wait<void>(<Future<void>>[
        _syncService
            .pullStudyProgress(userId: userId, updatedAfter: pullUpdatedAfter)
            .then((records) => remoteProgress = records),
        _syncService
            .pullGrammarAttempts(userId: userId, updatedAfter: pullUpdatedAfter)
            .then((attempts) => remoteAttempts = attempts),
        _syncService
            .pullUserPreferences(userId: userId)
            .then((preferences) => remotePreferences = preferences),
        _syncService
            .pullDailyLogs(userId: userId, updatedAfter: pullUpdatedAfter)
            .then((logs) => remoteLogs = logs),
        _syncService
            .pullBookmarks(userId: userId, updatedAfter: pullUpdatedAfter)
            .then((bookmarks) => remoteBookmarks = bookmarks),
      ]);

      // 2단계: 원격 Pull 완료 직후 최신 로컬 5개 테이블을 읽어, Pull 대기 중 발생한
      // 신규 로컬 학습 기록이 오래된 원격 레코드로 덮어씌워지는 경쟁 상태를 방지합니다.
      late final Map<String, StudyProgress> localProgressMap;
      late final Map<String, GrammarAttempt> localAttemptsMap;
      late final UserPreferences localPreferences;
      late final Map<String, DailyStudyLog> localLogsMap;
      late final Map<String, UserBookmark> localBookmarksMap;

      await Future.wait<void>(<Future<void>>[
        _studyProgressRepository.getAllProgressMap().then((result) {
          localProgressMap = switch (result) {
            Ok(:final value) => value,
            Error(:final error) => throw error,
          };
        }),
        _grammarRepository.getAllAttemptsBySentenceId().then((result) {
          localAttemptsMap = switch (result) {
            Ok(:final value) => value,
            Error(:final error) => throw error,
          };
        }),
        _userActivityRepository.getPreferences().then((result) {
          localPreferences = switch (result) {
            Ok(:final value) => value,
            Error(:final error) => throw error,
          };
        }),
        _userActivityRepository
            .getDailyLogsSince(_allHistoryMinDateKey)
            .then((result) {
              localLogsMap = switch (result) {
                Ok(:final value) => value,
                Error(:final error) => throw error,
              };
            }),
        _bookmarkRepository.getAllBookmarksMap().then((result) {
          localBookmarksMap = switch (result) {
            Ok(:final value) => value,
            Error(:final error) => throw error,
          };
        }),
      ]);

      // 2단계: 로컬 배치 병합 및 Push 대상 산출 (SQLite 쓰기 경합 방지를 위해 순차 배치 실행)
      final progressPlan = await _mergeStudyProgressLocally(
        remoteList: remoteProgress,
        localMap: localProgressMap,
      );
      final attemptsPlan = await _mergeGrammarAttemptsLocally(
        remoteList: remoteAttempts,
        localMap: localAttemptsMap,
      );
      final preferencesToPush = await _mergeUserPreferencesLocally(
        remote: remotePreferences,
        local: localPreferences,
      );
      final logsPlan = await _mergeDailyLogsLocally(
        remoteLogs: remoteLogs,
        localMap: localLogsMap,
      );
      final bookmarksPlan = await _mergeBookmarksLocally(
        remoteList: remoteBookmarks,
        localMap: localBookmarksMap,
      );

      // 3단계: 원격 동시 Push
      final pushTasks = <Future<void>>[
        if (progressPlan.recordsToPush.isNotEmpty)
          _syncService.pushStudyProgress(
            userId: userId,
            dirtyRecords: progressPlan.recordsToPush,
          ),
        if (attemptsPlan.recordsToPush.isNotEmpty)
          _syncService.pushGrammarAttempts(
            userId: userId,
            dirtyAttempts: attemptsPlan.recordsToPush,
          ),
        if (preferencesToPush != null)
          _syncService.pushUserPreferences(
            userId: userId,
            preferences: preferencesToPush,
          ),
        if (logsPlan.recordsToPush.isNotEmpty)
          _syncService.pushDailyLogs(
            userId: userId,
            dirtyLogs: logsPlan.recordsToPush,
          ),
        if (bookmarksPlan.recordsToPush.isNotEmpty)
          _syncService.pushBookmarks(
            userId: userId,
            dirtyBookmarks: bookmarksPlan.recordsToPush,
          ),
      ];
      if (pushTasks.isNotEmpty) {
        await Future.wait<void>(pushTasks);
      }

      // 4단계: 업로드 완료된 레코드의 isDirty 플래그 낙관적 동시성 해제 및 증분 워터마크 갱신
      await _clearSyncedDirtyFlags(
        dirtyProgressUpdatedAt: progressPlan.dirtyUpdatedAtById,
        dirtyAttemptUpdatedAt: attemptsPlan.dirtyUpdatedAtById,
        pushedPreferences: preferencesToPush,
        dirtyLogUpdatedAt: logsPlan.dirtyUpdatedAtById,
        dirtyBookmarkUpdatedAt: bookmarksPlan.dirtyUpdatedAtById,
      );

      final checkpointResult = await _userActivityRepository.saveLastSyncedAt(
        userId: checkpointKey,
        syncedAt: syncStartedAt,
      );
      switch (checkpointResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }

      return Result.ok(
        SyncSummary(
          pushedProgressCount: progressPlan.recordsToPush.length,
          pulledProgressCount: progressPlan.pulledCount,
          pushedAttemptCount: attemptsPlan.recordsToPush.length,
          pulledAttemptCount: attemptsPlan.pulledCount,
          pushedLogCount: logsPlan.recordsToPush.length,
          pulledLogCount: logsPlan.pulledCount,
          pushedBookmarkCount: bookmarksPlan.recordsToPush.length,
          pulledBookmarkCount: bookmarksPlan.pulledCount,
          syncedAt: _nowUtc(),
        ),
      );
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  /// 로그아웃 또는 계정 탈퇴 시 기기의 사용자 학습 데이터 5개 테이블만 초기화합니다.
  ///
  /// 진행 중인 백그라운드 동기화가 로컬 데이터를 되살리지 못하도록 [_executionQueue]로 직렬화합니다.
  /// 3,000단어·구문 예문 등 정적 번들 테이블은 그대로 유지됩니다.
  Future<Result<void>> clearLocalUserData() {
    return _enqueueSerialized(_clearLocalUserDataUnlocked);
  }

  Future<Result<void>> _clearLocalUserDataUnlocked() async {
    try {
      final progressResult = await _studyProgressRepository.clearAllProgress();
      switch (progressResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      final attemptsResult = await _grammarRepository.clearAllAttempts();
      switch (attemptsResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      final activityResult = await _userActivityRepository.clearAllActivity();
      switch (activityResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      final bookmarkResult = await _bookmarkRepository.clearAllBookmarks();
      switch (bookmarkResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  /// 계정 탈퇴 시 Firestore에 저장된 사용자의 모든 학습 데이터를 영구 삭제합니다.
  ///
  /// 진행 중인 백그라운드 Push가 삭제 직후 문서를 재생성하지 못하도록 [_executionQueue]로 직렬화하며,
  /// 반드시 Firebase Auth 계정 삭제(`deleteAccount`) 이전에 호출해야 보안 규칙을 통과합니다.
  Future<Result<void>> deleteAllRemoteUserData({required String userId}) {
    return _enqueueSerialized(() async {
      try {
        await _syncService.deleteAllUserData(userId: userId);
        return const Result.ok(null);
      } on Exception catch (error, stackTrace) {
        return Result.error(error, stackTrace);
      }
    });
  }

  Future<_TableSyncPlan<StudyProgress>> _mergeStudyProgressLocally({
    required List<StudyProgress> remoteList,
    required Map<String, StudyProgress> localMap,
  }) async {
    final remoteMap = <String, StudyProgress>{
      for (final record in remoteList) record.wordId: record,
    };

    final recordsToPull = <StudyProgress>[
      for (final remote in remoteList)
        if (localMap[remote.wordId] == null ||
            remote.updatedAt.isAfter(localMap[remote.wordId]!.updatedAt))
          remote.copyWith(isDirty: false),
    ];

    if (recordsToPull.isNotEmpty) {
      final saveResult = await _studyProgressRepository.saveProgressBatch(
        recordsToPull,
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    final dirtyResult = await _studyProgressRepository.getDirtyProgress();
    final dirtyList = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    // 원격에 없거나 로컬이 같거나 더 최신인 미동기화 레코드만 업로드합니다.
    final recordsToPush = dirtyList
        .where((local) {
          final remote = remoteMap[local.wordId];
          return remote == null || !local.updatedAt.isBefore(remote.updatedAt);
        })
        .toList(growable: false);

    return _TableSyncPlan<StudyProgress>(
      pulledCount: recordsToPull.length,
      recordsToPush: recordsToPush,
      dirtyUpdatedAtById: <String, DateTime>{
        for (final record in dirtyList) record.wordId: record.updatedAt,
      },
    );
  }

  Future<_TableSyncPlan<GrammarAttempt>> _mergeGrammarAttemptsLocally({
    required List<GrammarAttempt> remoteList,
    required Map<String, GrammarAttempt> localMap,
  }) async {
    final remoteMap = <String, GrammarAttempt>{
      for (final attempt in remoteList) attempt.sentenceId: attempt,
    };

    final attemptsToPull = <GrammarAttempt>[
      for (final remote in remoteList)
        if (localMap[remote.sentenceId] == null ||
            remote.updatedAt.isAfter(localMap[remote.sentenceId]!.updatedAt))
          remote.copyWith(isDirty: false),
    ];

    if (attemptsToPull.isNotEmpty) {
      final saveResult = await _grammarRepository.saveAttemptsBatch(
        attemptsToPull,
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    final dirtyResult = await _grammarRepository.getDirtyAttempts();
    final dirtyList = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final attemptsToPush = dirtyList
        .where((local) {
          final remote = remoteMap[local.sentenceId];
          return remote == null || !local.updatedAt.isBefore(remote.updatedAt);
        })
        .toList(growable: false);

    return _TableSyncPlan<GrammarAttempt>(
      pulledCount: attemptsToPull.length,
      recordsToPush: attemptsToPush,
      dirtyUpdatedAtById: <String, DateTime>{
        for (final attempt in dirtyList) attempt.sentenceId: attempt.updatedAt,
      },
    );
  }

  Future<UserPreferences?> _mergeUserPreferencesLocally({
    required UserPreferences? remote,
    required UserPreferences local,
  }) async {
    if (remote == null ||
        (local.isDirty && !local.updatedAt.isBefore(remote.updatedAt))) {
      return local;
    }

    if (remote.updatedAt.isAfter(local.updatedAt) || !local.isDirty) {
      final saveResult = await _userActivityRepository.savePreferences(
        remote.copyWith(isDirty: false),
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }
    return null;
  }

  Future<_TableSyncPlan<DailyStudyLog>> _mergeDailyLogsLocally({
    required List<DailyStudyLog> remoteLogs,
    required Map<String, DailyStudyLog> localMap,
  }) async {
    final logsToUpsert = <DailyStudyLog>[];
    for (final remote in remoteLogs) {
      final local = localMap[remote.dateKey];
      if (local == null) {
        logsToUpsert.add(remote.copyWith(isDirty: false));
        continue;
      }

      final mergedVocab = math.max(local.vocabCount, remote.vocabCount);
      final mergedGrammar = math.max(local.grammarCount, remote.grammarCount);
      if (mergedVocab != local.vocabCount ||
          mergedGrammar != local.grammarCount) {
        final needsPushBack =
            mergedVocab > remote.vocabCount ||
            mergedGrammar > remote.grammarCount;
        final latestUpdated = remote.updatedAt.isAfter(local.updatedAt)
            ? remote.updatedAt
            : local.updatedAt;
        logsToUpsert.add(
          DailyStudyLog(
            dateKey: remote.dateKey,
            vocabCount: mergedVocab,
            grammarCount: mergedGrammar,
            updatedAt: latestUpdated,
            isDirty: needsPushBack,
          ),
        );
      }
    }

    if (logsToUpsert.isNotEmpty) {
      final saveResult = await _userActivityRepository.saveDailyLogsBatch(
        logsToUpsert,
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    final dirtyResult = await _userActivityRepository.getDirtyDailyLogs();
    final dirtyLogs = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    return _TableSyncPlan<DailyStudyLog>(
      pulledCount: logsToUpsert.length,
      recordsToPush: dirtyLogs,
      dirtyUpdatedAtById: <String, DateTime>{
        for (final log in dirtyLogs) log.dateKey: log.updatedAt,
      },
    );
  }

  Future<_TableSyncPlan<UserBookmark>> _mergeBookmarksLocally({
    required List<UserBookmark> remoteList,
    required Map<String, UserBookmark> localMap,
  }) async {
    final remoteMap = <String, UserBookmark>{
      for (final bookmark in remoteList) bookmark.bookmarkId: bookmark,
    };

    final bookmarksToPull = <UserBookmark>[
      for (final remote in remoteList)
        if (localMap[remote.bookmarkId] == null ||
            remote.updatedAt.isAfter(localMap[remote.bookmarkId]!.updatedAt))
          remote.copyWith(isDirty: false),
    ];

    if (bookmarksToPull.isNotEmpty) {
      final saveResult = await _bookmarkRepository.saveBookmarksBatch(
        bookmarksToPull,
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    final dirtyResult = await _bookmarkRepository.getDirtyBookmarks();
    final dirtyList = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final bookmarksToPush = dirtyList
        .where((local) {
          final remote = remoteMap[local.bookmarkId];
          return remote == null || !local.updatedAt.isBefore(remote.updatedAt);
        })
        .toList(growable: false);

    return _TableSyncPlan<UserBookmark>(
      pulledCount: bookmarksToPull.length,
      recordsToPush: bookmarksToPush,
      dirtyUpdatedAtById: <String, DateTime>{
        for (final bookmark in dirtyList)
          bookmark.bookmarkId: bookmark.updatedAt,
      },
    );
  }

  Future<void> _clearSyncedDirtyFlags({
    required Map<String, DateTime> dirtyProgressUpdatedAt,
    required Map<String, DateTime> dirtyAttemptUpdatedAt,
    required UserPreferences? pushedPreferences,
    required Map<String, DateTime> dirtyLogUpdatedAt,
    required Map<String, DateTime> dirtyBookmarkUpdatedAt,
  }) async {
    if (dirtyProgressUpdatedAt.isNotEmpty) {
      final markResult = await _studyProgressRepository.markAsSynced(
        dirtyProgressUpdatedAt,
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    if (dirtyAttemptUpdatedAt.isNotEmpty) {
      final markResult = await _grammarRepository.markAttemptsAsSynced(
        dirtyAttemptUpdatedAt,
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    if (pushedPreferences != null && pushedPreferences.isDirty) {
      final markResult = await _userActivityRepository.markPreferencesAsSynced(
        ifUpdatedAtOrBefore: pushedPreferences.updatedAt,
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    if (dirtyLogUpdatedAt.isNotEmpty) {
      final markResult = await _userActivityRepository.markDailyLogsAsSynced(
        dirtyLogUpdatedAt,
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    if (dirtyBookmarkUpdatedAt.isNotEmpty) {
      final markResult = await _bookmarkRepository.markBookmarksAsSynced(
        dirtyBookmarkUpdatedAt,
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }
  }
}

/// 테이블별 로컬 병합 결과와 후속 원격 Push 및 `isDirty` 정리 대상을 묶는 내부 값 객체입니다.
@immutable
final class _TableSyncPlan<T> {
  const _TableSyncPlan({
    required this.pulledCount,
    required this.recordsToPush,
    required this.dirtyUpdatedAtById,
  });

  final int pulledCount;
  final List<T> recordsToPush;
  final Map<String, DateTime> dirtyUpdatedAtById;
}
