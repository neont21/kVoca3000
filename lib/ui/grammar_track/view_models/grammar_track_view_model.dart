import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/chunk_mistake_explainer.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// Track 2 단어 연계 구문·문법 끊어 읽기 퀴즈 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<GrammarTrackViewModel, GrammarTrackUiState>
grammarTrackViewModelProvider =
    AsyncNotifierProvider<GrammarTrackViewModel, GrammarTrackUiState>(
      GrammarTrackViewModel.new,
    );

/// Track 2 추천 구문 로드, 8대 카테고리 필터링, 단어 단위 끊어 읽기 퀴즈 및
/// 청크 단위 오답 이유 자동 해설을 관리하는 ViewModel입니다.
final class GrammarTrackViewModel extends AsyncNotifier<GrammarTrackUiState> {
  Set<GrammarCategory> _selectedCategories = GrammarCategory.values.toSet();
  bool _onlyWrongSentences = false;

  @override
  Future<GrammarTrackUiState> build() async {
    final activityRepository = ref.read(userActivityRepositoryProvider);
    final preferencesResult = await activityRepository.getPreferences();
    switch (preferencesResult) {
      case Ok(:final value):
        if (value.selectedGrammarCategories.isNotEmpty) {
          _selectedCategories = value.selectedGrammarCategories.toSet();
        }
      case Error():
        // 옵션 조회 실패 시 기본값(전체 8대 카테고리)으로 안전하게 진행합니다.
        break;
    }

    // Track 1 학습 또는 백그라운드 동기화로 진도가 변경될 때,
    // 사용자가 현재 문장을 풀이 중이 아닌 경우에만 안전하게 추천 순위를 재계산합니다.
    ref.listen(studyProgressStreamProvider, (previous, next) {
      if (previous == null || !next.hasValue) {
        return;
      }
      final currentState = state.value;
      if (currentState == null || currentState.isActivelyStudying) {
        return;
      }
      unawaited(refresh());
    });
    return _loadRecommendations(_selectedCategories);
  }

  /// 누적 오답 이력이 있는 구문만 모아 복습하는 필터를 토글합니다.
  Future<void> toggleWrongOnlyFilter() async {
    _onlyWrongSentences = !_onlyWrongSentences;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _loadRecommendations(_selectedCategories),
    );
  }

  /// 사용자가 선택한 문법 카테고리 집합 [categories]를 영구 저장하고 추천 구문을 다시 불러옵니다.
  ///
  /// 빈 집합이 전달되면 전체 8대 카테고리로 복원합니다.
  Future<void> applyCategories(Set<GrammarCategory> categories) async {
    final normalized = categories.isEmpty
        ? GrammarCategory.values.toSet()
        : Set<GrammarCategory>.of(categories);
    _selectedCategories = normalized;
    await _persistGrammarPreferences();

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

  /// 끊어 읽기 퀴즈에서 사용할 역할 브러시 [brush]를 선택합니다.
  void selectBrush(ChunkHighlightBucket brush) {
    final currentState = state.value;
    if (currentState == null || currentState.activeBrush == brush) {
      return;
    }
    state = AsyncValue.data(currentState.copyWith(activeBrush: brush));
  }

  /// 끊어 읽기 퀴즈에서 [wordIndex] 위치의 단어에 현재 브러시를 칠하거나 해제합니다.
  void toggleWordAssignment(int wordIndex) {
    final currentState = state.value;
    if (currentState == null ||
        currentState.quizFeedback == QuizFeedback.correct) {
      return;
    }
    final nextAssigned = Map<int, ChunkHighlightBucket>.of(
      currentState.assignedBuckets,
    );
    if (nextAssigned[wordIndex] == currentState.activeBrush) {
      nextAssigned.remove(wordIndex);
    } else {
      nextAssigned[wordIndex] = currentState.activeBrush;
    }
    state = AsyncValue.data(
      currentState.copyWith(
        assignedBuckets: Map<int, ChunkHighlightBucket>.unmodifiable(
          nextAssigned,
        ),
        quizFeedback: QuizFeedback.pending,
        mistakeExplanations: const <ChunkMistakeExplanation>[],
      ),
    );
  }

  /// 끊어 읽기 퀴즈의 현재 칠하기 선택을 초기화합니다.
  void resetQuizAssignments() {
    final currentState = state.value;
    if (currentState == null) {
      return;
    }
    state = AsyncValue.data(
      currentState.copyWith(
        assignedBuckets: const <int, ChunkHighlightBucket>{},
        quizFeedback: QuizFeedback.pending,
        mistakeExplanations: const <ChunkMistakeExplanation>[],
      ),
    );
  }

  /// 끊어 읽기 퀴즈에서 사용자가 칠한 단어별 역할을 정답과 비교하고 풀이 기록([GrammarAttempt])을 저장합니다.
  ///
  /// 오답일 경우 틀린 모든 구문 청크에 대한 오답 이유 설명을 자동 생성해 상태에 포함합니다.
  Future<void> submitChunkingQuiz() async {
    final currentState = state.value;
    final currentItem = currentState?.currentItem;
    if (currentState == null ||
        currentItem == null ||
        !currentState.canSubmitQuiz) {
      return;
    }

    var isAllCorrect = true;
    for (final token in currentState.quizWordTokens) {
      final assigned = currentState.assignedBuckets[token.index];
      if (token.expectedBucket != null && assigned != token.expectedBucket) {
        isAllCorrect = false;
        break;
      }
      if (token.expectedBucket == null && assigned != null) {
        isAllCorrect = false;
        break;
      }
    }

    final saved = await _saveAttemptRecord(
      sentenceId: currentItem.sentence.id,
      isCorrect: isAllCorrect,
    );
    if (!saved) {
      return;
    }

    final explanations = isAllCorrect
        ? const <ChunkMistakeExplanation>[]
        : explainChunkMistakes(
            sentence: currentItem.sentence,
            wordTokens: currentState.quizWordTokens,
            assignedBuckets: currentState.assignedBuckets,
          );
    final newlyMastered = isAllCorrect && !currentItem.isMastered;
    final wasWrong = _isWrongItem(currentItem);
    final nextWrongCount = switch ((isAllCorrect, wasWrong)) {
      (true, true) =>
        currentState.wrongSentenceCount > 0
            ? currentState.wrongSentenceCount - 1
            : 0,
      (false, false) => currentState.wrongSentenceCount + 1,
      _ => currentState.wrongSentenceCount,
    };

    final updatedCategoryProgress = await _loadCategoryProgress();
    state = AsyncValue.data(
      currentState.copyWith(
        quizFeedback: isAllCorrect
            ? QuizFeedback.correct
            : QuizFeedback.incorrect,
        mistakeExplanations: explanations,
        masteredCount: newlyMastered
            ? currentState.masteredCount + 1
            : currentState.masteredCount,
        wrongSentenceCount: nextWrongCount,
        categoryProgress: updatedCategoryProgress,
      ),
    );
  }

  /// 다음 추천 문장으로 이동합니다.
  ///
  /// 오답 복습 모드에서 현재 문장을 정답으로 졸업한 경우 목록에서 즉시 제외하며,
  /// 남은 오답 문장이 없으면 빈 상태('오답 복습할 구문이 없습니다')로 전환합니다.
  void moveToNextSentence() {
    unawaited(ref.read(ttsServiceProvider).stop());
    final currentState = state.value;
    if (currentState == null || currentState.recommendations.isEmpty) {
      return;
    }

    if (currentState.onlyWrongSentences &&
        currentState.quizFeedback == QuizFeedback.correct) {
      final remaining = List<RecommendedGrammarSentence>.of(
        currentState.recommendations,
      )..removeAt(currentState.currentIndex);
      if (remaining.isEmpty) {
        state = AsyncValue.data(
          currentState.copyWith(
            recommendations: const <RecommendedGrammarSentence>[],
            currentIndex: 0,
            quizWordTokens: const <QuizWordToken>[],
            assignedBuckets: const <int, ChunkHighlightBucket>{},
            quizFeedback: QuizFeedback.pending,
            mistakeExplanations: const <ChunkMistakeExplanation>[],
          ),
        );
        return;
      }
      final nextIndex = currentState.currentIndex % remaining.length;
      final nextSentence = remaining[nextIndex].sentence;
      state = AsyncValue.data(
        currentState.copyWith(
          recommendations: List<RecommendedGrammarSentence>.unmodifiable(
            remaining,
          ),
          currentIndex: nextIndex,
          quizWordTokens: _tokenizeSentenceForQuiz(nextSentence),
          assignedBuckets: const <int, ChunkHighlightBucket>{},
          quizFeedback: QuizFeedback.pending,
          mistakeExplanations: const <ChunkMistakeExplanation>[],
        ),
      );
      return;
    }

    final nextIndex =
        (currentState.currentIndex + 1) % currentState.recommendations.length;
    final nextSentence = currentState.recommendations[nextIndex].sentence;

    state = AsyncValue.data(
      currentState.copyWith(
        currentIndex: nextIndex,
        quizWordTokens: _tokenizeSentenceForQuiz(nextSentence),
        assignedBuckets: const <int, ChunkHighlightBucket>{},
        quizFeedback: QuizFeedback.pending,
        mistakeExplanations: const <ChunkMistakeExplanation>[],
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

  Future<bool> _saveAttemptRecord({
    required String sentenceId,
    required bool isCorrect,
  }) async {
    final grammarRepository = ref.read(grammarRepositoryProvider);
    final attemptsResult = await grammarRepository.getAllAttemptsBySentenceId();
    final int previousWrongCount;
    switch (attemptsResult) {
      case Ok(:final value):
        previousWrongCount = value[sentenceId]?.wrongCount ?? 0;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return false;
    }

    final now = DateTime.now().toUtc();
    final saveResult = await grammarRepository.saveAttempt(
      GrammarAttempt(
        sentenceId: sentenceId,
        isCorrect: isCorrect,
        wrongCount: isCorrect ? previousWrongCount : previousWrongCount + 1,
        lastAttemptedAt: now,
        updatedAt: now,
      ),
    );
    switch (saveResult) {
      case Ok():
        final activityResult = await ref
            .read(userActivityRepositoryProvider)
            .recordStudyActivity(studiedAt: DateTime.now(), grammarDelta: 1);
        switch (activityResult) {
          case Ok():
            break;
          case Error():
            // 일별 활동 로그 기록 실패는 핵심 구문 풀이 저장을 막지 않습니다.
            break;
        }
        ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();
        return true;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return false;
    }
  }

  Future<void> _persistGrammarPreferences() async {
    final activityRepository = ref.read(userActivityRepositoryProvider);
    final now = DateTime.now().toUtc();
    final currentResult = await activityRepository.getPreferences();
    final basePreferences = switch (currentResult) {
      Ok(:final value) => value,
      Error() => UserPreferences.defaults(now: now),
    };
    final updatedPreferences = basePreferences.copyWith(
      selectedGrammarCategories: List<GrammarCategory>.unmodifiable(
        _selectedCategories,
      ),
      updatedAt: now,
      isDirty: true,
    );
    final saveResult = await activityRepository.savePreferences(
      updatedPreferences,
    );
    switch (saveResult) {
      case Ok():
        break;
      case Error():
        // 옵션 영속화 실패는 현재 화면 상호작용을 차단하지 않습니다.
        break;
    }
  }

  Future<GrammarTrackUiState> _loadRecommendations(
    Set<GrammarCategory> categories,
  ) async {
    final recommendUseCase = ref.read(recommendGrammarSentencesUseCaseProvider);
    final result = await recommendUseCase.execute(categories: categories);

    final List<RecommendedGrammarSentence> rawRecommendations;
    switch (result) {
      case Ok(:final value):
        rawRecommendations = value;
      case Error(:final error):
        throw error;
    }

    // 끊어 읽기 메타데이터(chunks)가 있는 구문 문장만 Track 2 퀴즈 대상으로 필터링하고,
    // 오답 복습 모드일 때는 오답 이력 문장만, 일반 모드에서는 미완료(미풀이·오답) 문장을 우선 배치합니다.
    final chunkedItems = rawRecommendations
        .where((item) => item.sentence.chunks.isNotEmpty)
        .toList(growable: false);
    final wrongItems = chunkedItems.where(_isWrongItem).toList()
      ..sort((first, second) {
        final wrongDiff = second.wrongCount.compareTo(first.wrongCount);
        if (wrongDiff != 0) {
          return wrongDiff;
        }
        return second.priorityScore.compareTo(first.priorityScore);
      });
    final pendingItems = chunkedItems
        .where((item) => !item.isMastered)
        .toList(growable: false);
    final masteredCount = chunkedItems.length - pendingItems.length;

    final activeQueue = List<RecommendedGrammarSentence>.unmodifiable(
      _onlyWrongSentences
          ? wrongItems
          : (pendingItems.isNotEmpty ? pendingItems : chunkedItems),
    );
    final initialWordTokens = activeQueue.isEmpty
        ? const <QuizWordToken>[]
        : _tokenizeSentenceForQuiz(activeQueue.first.sentence);
    final categoryProgress = await _loadCategoryProgress();

    return GrammarTrackUiState(
      selectedCategories: Set<GrammarCategory>.unmodifiable(categories),
      onlyWrongSentences: _onlyWrongSentences,
      wrongSentenceCount: wrongItems.length,
      recommendations: activeQueue,
      currentIndex: 0,
      activeBrush: ChunkHighlightBucket.subject,
      quizWordTokens: initialWordTokens,
      assignedBuckets: const <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
      masteredCount: masteredCount,
      totalSentenceCount: chunkedItems.length,
      categoryProgress: categoryProgress,
    );
  }

  /// 8대 문법 카테고리 전체의 완료·오답 진도를 집계해 4단계 로드맵 필터 시트에 제공합니다.
  Future<Map<GrammarCategory, GrammarCategoryProgress>>
  _loadCategoryProgress() async {
    final grammarRepository = ref.read(grammarRepositoryProvider);
    final sentencesResult = await grammarRepository.getSentencesByCategories(
      const <GrammarCategory>{},
    );
    final attemptsResult = await grammarRepository.getAllAttemptsBySentenceId();

    final allSentences = switch (sentencesResult) {
      Ok(:final value) => value,
      Error() => const <GrammarSentence>[],
    };
    final attemptsById = switch (attemptsResult) {
      Ok(:final value) => value,
      Error() => const <String, GrammarAttempt>{},
    };

    final totalCounts = <GrammarCategory, int>{
      for (final category in GrammarCategory.values) category: 0,
    };
    final masteredCounts = <GrammarCategory, int>{
      for (final category in GrammarCategory.values) category: 0,
    };
    final wrongCounts = <GrammarCategory, int>{
      for (final category in GrammarCategory.values) category: 0,
    };

    for (final sentence in allSentences) {
      if (sentence.chunks.isEmpty) {
        continue;
      }
      final category = sentence.grammarCategory;
      totalCounts[category] = (totalCounts[category] ?? 0) + 1;
      final attempt = attemptsById[sentence.id];
      if (attempt != null) {
        if (attempt.isCorrect) {
          masteredCounts[category] = (masteredCounts[category] ?? 0) + 1;
        } else {
          wrongCounts[category] = (wrongCounts[category] ?? 0) + 1;
        }
      }
    }

    return Map<GrammarCategory, GrammarCategoryProgress>.unmodifiable(
      <GrammarCategory, GrammarCategoryProgress>{
        for (final category in GrammarCategory.values)
          category: GrammarCategoryProgress(
            totalCount: totalCounts[category] ?? 0,
            masteredCount: masteredCounts[category] ?? 0,
            wrongCount: wrongCounts[category] ?? 0,
          ),
      },
    );
  }

  /// 가장 최근 풀이가 오답인 미해결 문장인지 판별합니다.
  ///
  /// 다시 풀어 정답을 맞히면(`isMastered == true`) 오답 복습 목록에서 졸업합니다.
  bool _isWrongItem(RecommendedGrammarSentence item) {
    return !item.isUnattempted && !item.isMastered;
  }

  /// 문장을 공백 기준 개별 단어 토큰으로 분해하고, 각 단어에 매칭되는 정답 구문 역할과 청크 인덱스를 계산합니다.
  List<QuizWordToken> _tokenizeSentenceForQuiz(GrammarSentence sentence) {
    final matches = RegExp(r'\S+').allMatches(sentence.englishText);
    final tokens = <QuizWordToken>[];
    var wordIndex = 0;

    for (final match in matches) {
      final rawText = match.group(0)!;
      final (coreStart, coreEnd) = _trimPunctuationSpan(
        text: rawText,
        startOffset: match.start,
      );
      ChunkHighlightBucket? expectedBucket;
      int? matchedChunkIndex;
      for (var index = 0; index < sentence.chunks.length; index++) {
        final chunk = sentence.chunks[index];
        if (chunk.startIndex < coreEnd && chunk.endIndex > coreStart) {
          expectedBucket = ChunkHighlightBucket.fromChunkRole(chunk.role);
          matchedChunkIndex = index;
          break;
        }
      }
      tokens.add(
        QuizWordToken(
          index: wordIndex,
          text: rawText,
          expectedBucket: expectedBucket,
          chunkIndex: matchedChunkIndex,
        ),
      );
      wordIndex += 1;
    }

    return List<QuizWordToken>.unmodifiable(tokens);
  }

  (int, int) _trimPunctuationSpan({
    required String text,
    required int startOffset,
  }) {
    const punctuation = '.,!?;:"\'()';
    var localStart = 0;
    var localEnd = text.length;
    while (localStart < localEnd && punctuation.contains(text[localStart])) {
      localStart += 1;
    }
    while (localEnd > localStart && punctuation.contains(text[localEnd - 1])) {
      localEnd -= 1;
    }
    if (localStart >= localEnd) {
      return (startOffset, startOffset + text.length);
    }
    return (startOffset + localStart, startOffset + localEnd);
  }
}
