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
  const SyncUserDataUseCase({
    required this._studyProgressRepository,
    required this._grammarRepository,
    required this._userActivityRepository,
    required this._bookmarkRepository,
    required this._syncService,
  });

  final StudyProgressRepository _studyProgressRepository;
  final GrammarRepository _grammarRepository;
  final UserActivityRepository _userActivityRepository;
  final BookmarkRepository _bookmarkRepository;
  final SyncService _syncService;

  static const String _allHistoryMinDateKey = '2000-01-01';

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
  Future<Result<SyncSummary>> execute({required String userId}) async {
    try {
      final (pushedProgress, pulledProgress) = await _syncStudyProgress(userId);
      final (pushedAttempts, pulledAttempts) = await _syncGrammarAttempts(
        userId,
      );
      await _syncUserPreferences(userId);
      final (pushedLogs, pulledLogs) = await _syncDailyLogs(userId);
      final (pushedBookmarks, pulledBookmarks) = await _syncBookmarks(userId);

      return Result.ok(
        SyncSummary(
          pushedProgressCount: pushedProgress,
          pulledProgressCount: pulledProgress,
          pushedAttemptCount: pushedAttempts,
          pulledAttemptCount: pulledAttempts,
          pushedLogCount: pushedLogs,
          pulledLogCount: pulledLogs,
          pushedBookmarkCount: pushedBookmarks,
          pulledBookmarkCount: pulledBookmarks,
          syncedAt: DateTime.now().toUtc(),
        ),
      );
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  /// 로그아웃 또는 계정 탈퇴 시 기기의 사용자 학습 데이터 5개 테이블만 초기화합니다.
  ///
  /// 3,000단어·구문 예문 등 정적 번들 테이블은 그대로 유지됩니다.
  Future<Result<void>> clearLocalUserData() async {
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
  /// 반드시 Firebase Auth 계정 삭제(`deleteAccount`) 이전에 호출해야
  /// 보안 규칙(`request.auth.uid == userId`)을 통과할 수 있습니다.
  Future<Result<void>> deleteAllRemoteUserData({required String userId}) async {
    try {
      await _syncService.deleteAllUserData(userId: userId);
      return const Result.ok(null);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  Future<(int, int)> _syncStudyProgress(String userId) async {
    final remoteList = await _syncService.pullStudyProgress(userId: userId);
    final remoteMap = <String, StudyProgress>{
      for (final record in remoteList) record.wordId: record,
    };

    final localMapResult = await _studyProgressRepository.getAllProgressMap();
    final localMap = switch (localMapResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    var pulledCount = 0;
    for (final remote in remoteList) {
      final local = localMap[remote.wordId];
      if (local == null || remote.updatedAt.isAfter(local.updatedAt)) {
        final saveResult = await _studyProgressRepository.saveProgress(
          remote.copyWith(isDirty: false),
        );
        switch (saveResult) {
          case Ok():
            pulledCount += 1;
          case Error(:final error):
            throw error;
        }
      }
    }

    final dirtyResult = await _studyProgressRepository.getDirtyProgress();
    final dirtyList = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    // 원격에 없거나 로컬이 더 최신인 레코드만 업로드하여 오래된 로컬 기록의 덮어쓰기를 방지합니다.
    final recordsToPush = dirtyList
        .where((local) {
          final remote = remoteMap[local.wordId];
          return remote == null || local.updatedAt.isAfter(remote.updatedAt);
        })
        .toList(growable: false);

    if (recordsToPush.isNotEmpty) {
      await _syncService.pushStudyProgress(
        userId: userId,
        dirtyRecords: recordsToPush,
      );
    }
    if (dirtyList.isNotEmpty) {
      final markResult = await _studyProgressRepository.markAsSynced(
        dirtyList.map((record) => record.wordId),
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    return (recordsToPush.length, pulledCount);
  }

  Future<(int, int)> _syncGrammarAttempts(String userId) async {
    final remoteList = await _syncService.pullGrammarAttempts(userId: userId);
    final remoteMap = <String, GrammarAttempt>{
      for (final attempt in remoteList) attempt.sentenceId: attempt,
    };

    final localMapResult = await _grammarRepository.getAllAttemptsBySentenceId();
    final localMap = switch (localMapResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    var pulledCount = 0;
    for (final remote in remoteList) {
      final local = localMap[remote.sentenceId];
      if (local == null || remote.updatedAt.isAfter(local.updatedAt)) {
        final saveResult = await _grammarRepository.saveAttempt(
          remote.copyWith(isDirty: false),
        );
        switch (saveResult) {
          case Ok():
            pulledCount += 1;
          case Error(:final error):
            throw error;
        }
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
          return remote == null || local.updatedAt.isAfter(remote.updatedAt);
        })
        .toList(growable: false);

    if (attemptsToPush.isNotEmpty) {
      await _syncService.pushGrammarAttempts(
        userId: userId,
        dirtyAttempts: attemptsToPush,
      );
    }
    if (dirtyList.isNotEmpty) {
      final markResult = await _grammarRepository.markAttemptsAsSynced(
        dirtyList.map((attempt) => attempt.sentenceId),
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    return (attemptsToPush.length, pulledCount);
  }

  Future<void> _syncUserPreferences(String userId) async {
    final localResult = await _userActivityRepository.getPreferences();
    final local = switch (localResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final remote = await _syncService.pullUserPreferences(userId: userId);
    if (remote == null ||
        (local.isDirty && local.updatedAt.isAfter(remote.updatedAt))) {
      await _syncService.pushUserPreferences(
        userId: userId,
        preferences: local,
      );
      if (local.isDirty) {
        final saveResult = await _userActivityRepository.savePreferences(
          local.copyWith(isDirty: false),
        );
        switch (saveResult) {
          case Ok():
            break;
          case Error(:final error):
            throw error;
        }
      }
      return;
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
  }

  Future<(int, int)> _syncDailyLogs(String userId) async {
    final remoteLogs = await _syncService.pullDailyLogs(userId: userId);
    final localMapResult = await _userActivityRepository.getDailyLogsSince(
      _allHistoryMinDateKey,
    );
    final localMap = switch (localMapResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    var pulledCount = 0;
    for (final remote in remoteLogs) {
      final local = localMap[remote.dateKey];
      if (local == null) {
        final saveResult = await _userActivityRepository.saveDailyLog(
          remote.copyWith(isDirty: false),
        );
        switch (saveResult) {
          case Ok():
            pulledCount += 1;
          case Error(:final error):
            throw error;
        }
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
        final saveResult = await _userActivityRepository.saveDailyLog(
          DailyStudyLog(
            dateKey: remote.dateKey,
            vocabCount: mergedVocab,
            grammarCount: mergedGrammar,
            updatedAt: latestUpdated,
            isDirty: needsPushBack,
          ),
        );
        switch (saveResult) {
          case Ok():
            pulledCount += 1;
          case Error(:final error):
            throw error;
        }
      }
    }

    final dirtyResult = await _userActivityRepository.getDirtyDailyLogs();
    final dirtyLogs = switch (dirtyResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    if (dirtyLogs.isNotEmpty) {
      await _syncService.pushDailyLogs(userId: userId, dirtyLogs: dirtyLogs);
      final markResult = await _userActivityRepository.markDailyLogsAsSynced(
        dirtyLogs.map((log) => log.dateKey),
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    return (dirtyLogs.length, pulledCount);
  }

  Future<(int, int)> _syncBookmarks(String userId) async {
    final remoteList = await _syncService.pullBookmarks(userId: userId);
    final remoteMap = <String, UserBookmark>{
      for (final bookmark in remoteList) bookmark.bookmarkId: bookmark,
    };

    final localMapResult = await _bookmarkRepository.getAllBookmarksMap();
    final localMap = switch (localMapResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    var pulledCount = 0;
    for (final remote in remoteList) {
      final local = localMap[remote.bookmarkId];
      if (local == null || remote.updatedAt.isAfter(local.updatedAt)) {
        final saveResult = await _bookmarkRepository.saveBookmark(
          remote.copyWith(isDirty: false),
        );
        switch (saveResult) {
          case Ok():
            pulledCount += 1;
          case Error(:final error):
            throw error;
        }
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
          return remote == null || local.updatedAt.isAfter(remote.updatedAt);
        })
        .toList(growable: false);

    if (bookmarksToPush.isNotEmpty) {
      await _syncService.pushBookmarks(
        userId: userId,
        dirtyBookmarks: bookmarksToPush,
      );
    }
    if (dirtyList.isNotEmpty) {
      final markResult = await _bookmarkRepository.markBookmarksAsSynced(
        dirtyList.map((bookmark) => bookmark.bookmarkId),
      );
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          throw error;
      }
    }

    return (bookmarksToPush.length, pulledCount);
  }
}
