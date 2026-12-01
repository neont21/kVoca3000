import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 홈 대시보드 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<HomeViewModel, HomeUiState> homeViewModelProvider =
    AsyncNotifierProvider<HomeViewModel, HomeUiState>(HomeViewModel.new);

/// 홈 대시보드의 초기 번들 시딩 및 학습 통계 집계를 담당하는 ViewModel입니다.
final class HomeViewModel extends AsyncNotifier<HomeUiState> {
  @override
  Future<HomeUiState> build() async {
    // Drift SSOT 학습 진도 변경 스트림을 구독해 Track 1 학습·동기화 시 자동 갱신
    ref.listen(studyProgressStreamProvider, (previous, next) {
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

    return HomeUiState(
      dueReviewCount: dueReviewCount,
      recommendedSentenceCount: recommendedSentenceCount,
      levelSummaries: List<LevelProgressSummary>.unmodifiable(summaries),
    );
  }
}
