import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 홈 대시보드 학습 잔디 히트맵에 표시할 주(week) 수 (16주 ≈ 최근 4개월).
const int _heatmapWeekCount = 16;

/// 연속 학습일(streak) 계산을 위해 추가로 조회할 과거 일수.
const int _streakLookbackDays = 180;

/// 홈 대시보드 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<HomeViewModel, HomeUiState> homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, HomeUiState>(HomeViewModel.new);

/// 홈 대시보드의 초기 번들 시딩 및 학습 통계 집계를 담당하는 ViewModel입니다.
final class HomeViewModel extends AsyncNotifier<HomeUiState> {
  @override
  Future<HomeUiState> build() async {
    // Drift SSOT 학습 진도·일별 활동 스트림을 구독해 Track 1/2 학습 시 자동 갱신
    ref.listen(studyProgressStreamProvider, (previous, next) {
      if (previous == null || !next.hasValue) {
        return;
      }
      unawaited(refresh());
    });
    ref.listen(recentDailyLogsStreamProvider, (previous, next) {
      if (previous == null || !next.hasValue) {
        return;
      }
      unawaited(refresh());
    });
    return _loadDashboard();
  }

  /// 대시보드 통계를 수동으로 다시 불러옵니다.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_loadDashboard);
  }

  Future<HomeUiState> _loadDashboard() async {
    final contentSyncRepository = ref.read(contentSyncRepositoryProvider);
    final vocabRepository = ref.read(vocabRepositoryProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final recommendUseCase = ref.read(recommendGrammarSentencesUseCaseProvider);
    final activityRepository = ref.read(userActivityRepositoryProvider);

    // 1. 앱 최초 실행 시 내장 번들이 로컬 DB에 시딩되도록 보장 (복구 불가 오류는 Riverpod에 전파)
    final seedResult = await contentSyncRepository.seedFromAssetsIfNeeded();
    switch (seedResult) {
      case Ok():
        break;
      case Error(:final error):
        throw error;
    }

    // 2. 전체 단어 조회 및 수준별 집계
    final allWordsResult = await vocabRepository.getWordsByLevels(
      WordLevel.values.toSet(),
    );
    final List<Word> allWords;
    switch (allWordsResult) {
      case Ok(:final value):
        allWords = value;
      case Error(:final error):
        throw error;
    }

    // 3. 전체 학습 진도 조회
    final progressMapResult = await progressRepository.getAllProgressMap();
    final Map<String, StudyProgress> progressMap;
    switch (progressMapResult) {
      case Ok(:final value):
        progressMap = value;
      case Error(:final error):
        throw error;
    }

    // 4. 현재 시각 기준 복습 도래 단어 수 조회
    final dueResult = await progressRepository.getDueProgress(
      asOf: DateTime.now().toUtc(),
    );
    final int dueReviewCount;
    switch (dueResult) {
      case Ok(:final value):
        dueReviewCount = value.length;
      case Error(:final error):
        throw error;
    }

    // 5. Track 2 끊어 읽기 퀴즈 대상 구문 수 조회 (chunks가 있는 공식 구문만 집계)
    final recommendResult = await recommendUseCase.execute();
    final int recommendedSentenceCount;
    switch (recommendResult) {
      case Ok(:final value):
        recommendedSentenceCount = value
            .where((item) => item.sentence.chunks.isNotEmpty)
            .length;
      case Error(:final error):
        throw error;
    }

    final summaries = WordLevel.values
        .map((level) {
          final levelWords = allWords.where((word) => word.level == level);
          var totalCount = 0;
          var studiedCount = 0;
          for (final word in levelWords) {
            totalCount++;
            final progress = progressMap[word.id];
            if (progress != null && progress.repetitions > 0) {
              studiedCount++;
            }
          }
          return LevelProgressSummary(
            level: level,
            totalWords: totalCount,
            studiedWords: studiedCount,
          );
        })
        .toList(growable: false);

    // 6. 최근 일별 학습 로그 조회 및 12주 잔디·연속 학습일 계산
    final localNow = DateTime.now();
    final today = DateTime(localNow.year, localNow.month, localNow.day);
    final minDateKey = DailyStudyLog.formatDateKey(
      today.subtract(const Duration(days: _streakLookbackDays)),
    );
    final dailyLogsResult = await activityRepository.getDailyLogsSince(
      minDateKey,
    );
    final Map<String, DailyStudyLog> dailyLogs = switch (dailyLogsResult) {
      Ok(:final value) => value,
      Error() => const <String, DailyStudyLog>{},
    };

    final todayKey = DailyStudyLog.formatDateKey(today);
    final todayLog = dailyLogs[todayKey];
    final heatmapDays = _buildHeatmapDays(today: today, dailyLogs: dailyLogs);
    final streakDays = _computeCurrentStreakDays(
      today: today,
      dailyLogs: dailyLogs,
    );

    return HomeUiState(
      dueReviewCount: dueReviewCount,
      recommendedSentenceCount: recommendedSentenceCount,
      levelSummaries: List<LevelProgressSummary>.unmodifiable(summaries),
      todayVocabCount: todayLog?.vocabCount ?? 0,
      todayGrammarCount: todayLog?.grammarCount ?? 0,
      currentStreakDays: streakDays,
      heatmapDays: heatmapDays,
    );
  }

  /// 월요일 시작 기준 최근 12주(84칸) 학습 잔디 셀 목록을 생성합니다.
  List<StudyHeatmapDay> _buildHeatmapDays({
    required DateTime today,
    required Map<String, DailyStudyLog> dailyLogs,
  }) {
    final currentWeekMonday = today.subtract(
      Duration(days: today.weekday - DateTime.monday),
    );
    final startMonday = currentWeekMonday.subtract(
      const Duration(days: (_heatmapWeekCount - 1) * DateTime.daysPerWeek),
    );
    final totalCells = _heatmapWeekCount * DateTime.daysPerWeek;

    final cells = <StudyHeatmapDay>[];
    for (var offset = 0; offset < totalCells; offset++) {
      final cellDate = startMonday.add(Duration(days: offset));
      final dateKey = DailyStudyLog.formatDateKey(cellDate);
      final log = dailyLogs[dateKey];
      final isToday = cellDate == today;
      final isFuture = cellDate.isAfter(today);
      cells.add(
        StudyHeatmapDay(
          date: cellDate,
          dateKey: dateKey,
          vocabCount: isFuture ? 0 : (log?.vocabCount ?? 0),
          grammarCount: isFuture ? 0 : (log?.grammarCount ?? 0),
          heatmapLevel: isFuture ? 0 : (log?.heatmapLevel ?? 0),
          isToday: isToday,
          isFuture: isFuture,
        ),
      );
    }
    return List<StudyHeatmapDay>.unmodifiable(cells);
  }

  /// 오늘(또는 오늘 미학습 시 어제)부터 거꾸로 연속 학습일 수를 계산합니다.
  int _computeCurrentStreakDays({
    required DateTime today,
    required Map<String, DailyStudyLog> dailyLogs,
  }) {
    final todayKey = DailyStudyLog.formatDateKey(today);
    final studiedToday = (dailyLogs[todayKey]?.activityScore ?? 0) > 0;
    var cursor = studiedToday
        ? today
        : today.subtract(const Duration(days: 1));
    var streak = 0;

    while (streak <= _streakLookbackDays) {
      final key = DailyStudyLog.formatDateKey(cursor);
      final score = dailyLogs[key]?.activityScore ?? 0;
      if (score <= 0) {
        break;
      }
      streak += 1;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }
}
