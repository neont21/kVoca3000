import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// Track 2 단어 연계 구문·문법 학습 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<GrammarTrackViewModel, GrammarTrackUiState>
grammarTrackViewModelProvider =
    AsyncNotifierProvider<GrammarTrackViewModel, GrammarTrackUiState>(
      GrammarTrackViewModel.new,
    );

/// Track 2 추천 구문 로드, 8대 카테고리 필터링, 끊어 읽기 토글 및 어순 배열 퀴즈를
/// 관리하는 ViewModel입니다.
final class GrammarTrackViewModel extends AsyncNotifier<GrammarTrackUiState> {
  Set<GrammarCategory> _selectedCategories = GrammarCategory.values.toSet();

  @override
  Future<GrammarTrackUiState> build() async {
    // Track 1 학습 또는 백그라운드 동기화로 진도가 변경될 때,
    // 사용자가 어순 배열 퀴즈를 조합 중이 아닌 경우에만 안전하게 추천 순위를 재계산합니다.
    ref.listen(studyProgressStreamProvider, (previous, next) {
      if (previous == null || !next.hasValue) {
        return;
      }
      final currentState = state.value;
      if (currentState == null ||
          currentState.selectedTokenIndices.isNotEmpty) {
        return;
      }
      unawaited(refresh());
    });
    return _loadRecommendations(_selectedCategories);
  }

  /// 사용자가 선택한 문법 카테고리 집합 [categories]를 일괄 적용하고 추천 구문을 다시 불러옵니다.
  ///
  /// 빈 집합이 전달되면 전체 8대 카테고리로 복원합니다.
  Future<void> applyCategories(Set<GrammarCategory> categories) async {
    final normalized = categories.isEmpty
        ? GrammarCategory.values.toSet()
        : Set<GrammarCategory>.of(categories);
    _selectedCategories = normalized;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _loadRecommendations(_selectedCategories),
    );
  }

  /// 모든 8대 문법 카테고리를 전체 선택 상태로 되돌립니다.
  Future<void> selectAllCategories() async {
    if (_selectedCategories.length == GrammarCategory.values.length) {
      return;
    }
    await applyCategories(GrammarCategory.values.toSet());
  }

  /// 끊어 읽기(주어·동사·목적어·보어 하이라이트 및 수식어구 괄호) 표시를 전환합니다.
  void toggleChunking() {
    final currentState = state.value;
    if (currentState == null) {
      return;
    }
    state = AsyncValue.data(
      currentState.copyWith(showChunking: !currentState.showChunking),
    );
  }

  /// 어순 배열 퀴즈에서 [tokenIndex] 위치의 토큰을 선택하거나 마지막 선택을 해제합니다.
  void toggleQuizToken(int tokenIndex) {
    final currentState = state.value;
    if (currentState == null ||
        currentState.quizFeedback == QuizFeedback.correct) {
      return;
    }
    final nextSelected = List<int>.of(currentState.selectedTokenIndices);
    if (nextSelected.contains(tokenIndex)) {
      nextSelected.remove(tokenIndex);
    } else {
      nextSelected.add(tokenIndex);
    }
    state = AsyncValue.data(
      currentState.copyWith(
        selectedTokenIndices: List<int>.unmodifiable(nextSelected),
        quizFeedback: QuizFeedback.pending,
      ),
    );
  }

  /// 현재 어순 배열 퀴즈 선택을 초기화합니다.
  void resetQuizSelection() {
    final currentState = state.value;
    if (currentState == null) {
      return;
    }
    state = AsyncValue.data(
      currentState.copyWith(
        selectedTokenIndices: const <int>[],
        quizFeedback: QuizFeedback.pending,
      ),
    );
  }

  /// 조합한 어순을 정답과 비교하고 풀이 기록([GrammarAttempt])을 로컬 DB에 저장합니다.
  Future<void> submitQuiz() async {
    final currentState = state.value;
    final currentItem = currentState?.currentItem;
    if (currentState == null ||
        currentItem == null ||
        !currentState.canSubmitQuiz) {
      return;
    }

    final expectedTokens = _resolveExpectedTokens(currentItem.sentence);
    final assembledTokens = currentState.assembledTokens;
    final isCorrect = _areTokenListsEqual(assembledTokens, expectedTokens);

    final grammarRepository = ref.read(grammarRepositoryProvider);
    final attemptsResult = await grammarRepository.getAllAttemptsBySentenceId();
    final int previousWrongCount;
    switch (attemptsResult) {
      case Ok(:final value):
        previousWrongCount = value[currentItem.sentence.id]?.wrongCount ?? 0;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return;
    }

    final now = DateTime.now().toUtc();
    final saveResult = await grammarRepository.saveAttempt(
      GrammarAttempt(
        sentenceId: currentItem.sentence.id,
        isCorrect: isCorrect,
        wrongCount: isCorrect ? previousWrongCount : previousWrongCount + 1,
        lastAttemptedAt: now,
        updatedAt: now,
      ),
    );
    switch (saveResult) {
      case Ok():
        break;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return;
    }

    state = AsyncValue.data(
      currentState.copyWith(
        quizFeedback: isCorrect ? QuizFeedback.correct : QuizFeedback.incorrect,
      ),
    );
  }

  /// 다음 추천 문장으로 이동합니다.
  void moveToNextSentence() {
    final currentState = state.value;
    if (currentState == null || currentState.recommendations.isEmpty) {
      return;
    }
    final nextIndex =
        (currentState.currentIndex + 1) % currentState.recommendations.length;
    final nextSentence = currentState.recommendations[nextIndex].sentence;

    state = AsyncValue.data(
      currentState.copyWith(
        currentIndex: nextIndex,
        shuffledTokens: _buildDeterministicShuffledTokens(nextSentence),
        selectedTokenIndices: const <int>[],
        quizFeedback: QuizFeedback.pending,
      ),
    );
  }

  /// 추천 구문 목록을 수동으로 다시 불러옵니다.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _loadRecommendations(_selectedCategories),
    );
  }

  Future<GrammarTrackUiState> _loadRecommendations(
    Set<GrammarCategory> categories,
  ) async {
    final recommendUseCase = ref.read(recommendGrammarSentencesUseCaseProvider);
    final result = await recommendUseCase.execute(categories: categories);

    final List<RecommendedGrammarSentence> recommendations;
    switch (result) {
      case Ok(:final value):
        recommendations = value;
      case Error(:final error):
        throw error;
    }

    final initialShuffled = recommendations.isEmpty
        ? const <String>[]
        : _buildDeterministicShuffledTokens(recommendations.first.sentence);

    return GrammarTrackUiState(
      selectedCategories: Set<GrammarCategory>.unmodifiable(categories),
      recommendations: recommendations,
      currentIndex: 0,
      showChunking: true,
      shuffledTokens: initialShuffled,
      selectedTokenIndices: const <int>[],
      quizFeedback: QuizFeedback.pending,
    );
  }

  List<String> _resolveExpectedTokens(GrammarSentence sentence) {
    if (sentence.scrambleTokens.isNotEmpty) {
      return sentence.scrambleTokens;
    }
    return sentence.englishText
        .split(' ')
        .where((token) => token.isNotEmpty)
        .toList(growable: false);
  }

  /// 테스트 결정성을 보장하면서 정답 순서와 다르게 토큰을 회전·섞습니다.
  List<String> _buildDeterministicShuffledTokens(GrammarSentence sentence) {
    final expected = _resolveExpectedTokens(sentence);
    if (expected.length <= 1) {
      return List<String>.unmodifiable(expected);
    }
    final reversed = expected.reversed.toList(growable: false);
    if (!_areTokenListsEqual(reversed, expected)) {
      return List<String>.unmodifiable(reversed);
    }
    return List<String>.unmodifiable(<String>[
      ...expected.sublist(1),
      expected.first,
    ]);
  }

  bool _areTokenListsEqual(List<String> first, List<String> second) {
    if (first.length != second.length) {
      return false;
    }
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) {
        return false;
      }
    }
    return true;
  }
}
