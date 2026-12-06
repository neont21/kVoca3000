import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// Track 1 객관식 퀴즈의 기본 보기 개수 (4지선다).
const int _multipleChoiceOptionCount = 4;

/// Track 1 단어 학습 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<VocabTrackViewModel, VocabTrackUiState>
vocabTrackViewModelProvider =
    AsyncNotifierProvider<VocabTrackViewModel, VocabTrackUiState>(
      VocabTrackViewModel.new,
    );

/// Track 1 수준별 필터링, 복습 큐 구성, 플래시카드 및 4지선다 퀴즈를 관리하는 ViewModel입니다.
final class VocabTrackViewModel extends AsyncNotifier<VocabTrackUiState> {
  Set<WordLevel> _selectedLevels = WordLevel.values.toSet();
  bool _onlyWrongWords = false;
  bool _hideMasteredWords = false;
  VocabStudyMode _studyMode = VocabStudyMode.flashcard;
  List<Word> _levelWordPool = const <Word>[];

  @override
  Future<VocabTrackUiState> build() async {
    final activityRepository = ref.read(userActivityRepositoryProvider);
    final preferencesResult = await activityRepository.getPreferences();
    switch (preferencesResult) {
      case Ok(:final value):
        if (value.selectedWordLevels.isNotEmpty) {
          _selectedLevels = value.selectedWordLevels.toSet();
        }
        _hideMasteredWords = value.hideMasteredWords;
      case Error():
        // 옵션 조회 실패 시 기본값(전체 수준, 숨기기 꺼짐)으로 안전하게 진행합니다.
        break;
    }
    return _buildSession(levels: _selectedLevels, allowFreeReview: false);
  }

  /// 미해결 오답 단어만 모아 복습하는 필터를 토글합니다.
  Future<void> toggleWrongOnlyFilter() async {
    _onlyWrongWords = !_onlyWrongWords;
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _buildSession(levels: _selectedLevels, allowFreeReview: false),
    );
  }

  /// `확실함`/`쉬움`으로 평가한 단어를 향후 학습에서 완전히 숨기는 옵션을 토글하고 영구 저장합니다.
  ///
  /// 학습 세션 진행 중에는 현재 큐와 프로그레스바가 초기화되지 않도록 설정 플래그만 즉시 반영합니다.
  Future<void> toggleHideMasteredWords() async {
    _hideMasteredWords = !_hideMasteredWords;
    await _persistVocabPreferences();

    final currentState = state.value;
    if (currentState != null && currentState.isSessionInProgress) {
      state = AsyncValue.data(
        currentState.copyWith(hideMasteredWords: _hideMasteredWords),
      );
      return;
    }

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _buildSession(levels: _selectedLevels, allowFreeReview: false),
    );
  }

  /// 수준 범위 필터 [level]을 토글해 영구 저장하고 세션을 재구성합니다.
  ///
  /// 학습 세션이 이미 진행 중이거나 마지막 남은 필터를 해제하려는 경우 무시합니다.
  Future<void> toggleLevelFilter(WordLevel level) async {
    if (state.value?.isSessionInProgress ?? false) {
      return;
    }
    final nextLevels = Set<WordLevel>.of(_selectedLevels);
    if (nextLevels.contains(level)) {
      if (nextLevels.length == 1) {
        return;
      }
      nextLevels.remove(level);
    } else {
      nextLevels.add(level);
    }
    _selectedLevels = nextLevels;
    await _persistVocabPreferences();

    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _buildSession(levels: _selectedLevels, allowFreeReview: false),
    );
  }

  /// 학습 모드(플래시카드 / 4지선다 퀴즈)를 전환합니다.
  void setStudyMode(VocabStudyMode mode) {
    final currentState = state.value;
    if (currentState == null || currentState.studyMode == mode) {
      return;
    }
    _studyMode = mode;
    final currentCard = currentState.currentCard;
    final options =
        mode == VocabStudyMode.multipleChoice && currentCard != null
        ? _buildQuizOptionsForCard(currentCard, seedOffset: currentState.currentIndex)
        : const <VocabQuizOption>[];

    state = AsyncValue.data(
      currentState.copyWith(
        studyMode: mode,
        isRevealed: false,
        quizOptions: options,
        clearSelectedOption: true,
      ),
    );
  }

  /// 현재 플래시카드의 뒷면(뜻·예문·평점 버튼)을 공개합니다.
  void revealAnswer() {
    final currentState = state.value;
    if (currentState == null || currentState.isRevealed) {
      return;
    }
    state = AsyncValue.data(currentState.copyWith(isRevealed: true));
  }

  /// 현재 플래시카드에 FSRS-5 평점 [rating]을 적용해 저장하고 다음 카드로 진행합니다.
  Future<void> submitRating(ReviewRating rating) async {
    final currentState = state.value;
    final currentCard = currentState?.currentCard;
    if (currentState == null || currentCard == null) {
      return;
    }

    final saved = await _saveCardRating(card: currentCard, rating: rating);
    if (!saved) {
      return;
    }

    final wasWrong = _isWrongProgress(currentCard.progress);
    final isNowWrong = rating == ReviewRating.again;
    final nextWrongCount = switch ((wasWrong, isNowWrong)) {
      (false, true) => currentState.wrongWordCount + 1,
      (true, false) =>
        currentState.wrongWordCount > 0 ? currentState.wrongWordCount - 1 : 0,
      _ => currentState.wrongWordCount,
    };
    final newlyExcluded =
        _hideMasteredWords &&
        rating == ReviewRating.easy &&
        !currentCard.progress.isExcluded;
    _advanceToNextCard(
      currentState: currentState.copyWith(
        wrongWordCount: nextWrongCount,
        excludedWordCount: newlyExcluded
            ? currentState.excludedWordCount + 1
            : currentState.excludedWordCount,
      ),
      incrementCompleted: true,
    );
  }

  /// 4지선다 퀴즈에서 사용자가 보기 [optionIndex]를 선택했을 때 채점합니다.
  ///
  /// - 오답이면 즉시 [ReviewRating.again]으로 저장해 복습 및 Track 2 오답 연계에 반영합니다.
  /// - 정답이면 정답 피드백과 예문을 먼저 공개한 뒤, 사용자가 확신도(`긴가민가/알맞음/확실함`)를
  ///   선택하는 [confirmCorrectQuizConfidence] 시점에 FSRS-5에 반영합니다.
  Future<void> selectQuizOption(int optionIndex) async {
    final currentState = state.value;
    final currentCard = currentState?.currentCard;
    if (currentState == null ||
        currentCard == null ||
        currentState.hasAnsweredQuiz) {
      return;
    }
    if (optionIndex < 0 || optionIndex >= currentState.quizOptions.length) {
      return;
    }

    final chosenOption = currentState.quizOptions[optionIndex];
    if (chosenOption.isCorrect) {
      state = AsyncValue.data(
        currentState.copyWith(selectedOptionIndex: optionIndex),
      );
      return;
    }

    final saved = await _saveCardRating(
      card: currentCard,
      rating: ReviewRating.again,
    );
    if (!saved) {
      return;
    }

    final becameWrong = !_isWrongProgress(currentCard.progress);
    state = AsyncValue.data(
      currentState.copyWith(
        selectedOptionIndex: optionIndex,
        completedCount: currentState.completedCount + 1,
        wrongWordCount: becameWrong
            ? currentState.wrongWordCount + 1
            : currentState.wrongWordCount,
      ),
    );
  }

  /// 4지선다 퀴즈 정답 후 사용자가 선택한 확신도([ReviewRating.hard]/[ReviewRating.good]/[ReviewRating.easy])를
  /// FSRS-5에 저장하고 다음 단어로 즉시 이동합니다.
  Future<void> confirmCorrectQuizConfidence(ReviewRating rating) async {
    final currentState = state.value;
    final currentCard = currentState?.currentCard;
    if (currentState == null ||
        currentCard == null ||
        !currentState.hasAnsweredQuiz ||
        !currentState.isSelectedOptionCorrect) {
      return;
    }

    final saved = await _saveCardRating(card: currentCard, rating: rating);
    if (!saved) {
      return;
    }

    final wasWrong = _isWrongProgress(currentCard.progress);
    final nextWrongCount = wasWrong && currentState.wrongWordCount > 0
        ? currentState.wrongWordCount - 1
        : currentState.wrongWordCount;
    final newlyExcluded =
        _hideMasteredWords &&
        rating == ReviewRating.easy &&
        !currentCard.progress.isExcluded;

    _advanceToNextCard(
      currentState: currentState.copyWith(
        wrongWordCount: nextWrongCount,
        excludedWordCount: newlyExcluded
            ? currentState.excludedWordCount + 1
            : currentState.excludedWordCount,
      ),
      incrementCompleted: true,
    );
  }

  /// 4지선다 퀴즈 오답 결과를 확인한 뒤 다음 단어로 이동합니다.
  void moveToNextCardAfterQuiz() {
    final currentState = state.value;
    if (currentState == null ||
        !currentState.hasAnsweredQuiz ||
        currentState.isSelectedOptionCorrect) {
      return;
    }
    _advanceToNextCard(
      currentState: currentState,
      incrementCompleted: false,
    );
  }

  /// 현재 세션을 마친 뒤 다음 20단어(또는 자유 복습 배치)를 즉시 추가로 불러옵니다.
  Future<void> loadMoreWords() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _buildSession(levels: _selectedLevels, allowFreeReview: true),
    );
  }

  /// 현재 수준 필터 기준으로 세션을 새로고침합니다.
  Future<void> reloadSession() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(
      () => _buildSession(levels: _selectedLevels, allowFreeReview: false),
    );
  }

  Future<bool> _saveCardRating({
    required VocabStudyCard card,
    required ReviewRating rating,
  }) async {
    final scheduler = ref.read(fsrsSchedulerUseCaseProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final now = DateTime.now().toUtc();

    final updatedProgress = scheduler
        .reviewCard(current: card.progress, rating: rating, reviewedAt: now)
        .copyWith(
          isExcluded: rating == ReviewRating.easy && _hideMasteredWords
              ? true
              : (rating == ReviewRating.again ? false : card.progress.isExcluded),
        );

    final saveResult = await progressRepository.saveProgress(updatedProgress);
    switch (saveResult) {
      case Ok():
        final activityResult = await ref
            .read(userActivityRepositoryProvider)
            .recordStudyActivity(studiedAt: DateTime.now(), vocabDelta: 1);
        switch (activityResult) {
          case Ok():
            break;
          case Error():
            // 일별 활동 로그 기록 실패는 핵심 진도 저장을 막지 않습니다.
            break;
        }
        ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();
        return true;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return false;
    }
  }

  Future<void> _persistVocabPreferences() async {
    final activityRepository = ref.read(userActivityRepositoryProvider);
    final now = DateTime.now().toUtc();
    final currentResult = await activityRepository.getPreferences();
    final basePreferences = switch (currentResult) {
      Ok(:final value) => value,
      Error() => UserPreferences.defaults(now: now),
    };
    final updatedPreferences = basePreferences.copyWith(
      selectedWordLevels: List<WordLevel>.unmodifiable(_selectedLevels),
      hideMasteredWords: _hideMasteredWords,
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

  void _advanceToNextCard({
    required VocabTrackUiState currentState,
    required bool incrementCompleted,
  }) {
    unawaited(ref.read(ttsServiceProvider).stop());
    final scheduler = ref.read(fsrsSchedulerUseCaseProvider);
    final now = DateTime.now().toUtc();
    final nextIndex = currentState.currentIndex + 1;
    final nextCard = nextIndex < currentState.queue.length
        ? currentState.queue[nextIndex]
        : null;
    final nextPreviews = nextCard == null
        ? const <ReviewRating, Duration>{}
        : scheduler.previewIntervals(current: nextCard.progress, reviewedAt: now);
    final nextOptions =
        currentState.studyMode == VocabStudyMode.multipleChoice &&
            nextCard != null
        ? _buildQuizOptionsForCard(nextCard, seedOffset: nextIndex)
        : const <VocabQuizOption>[];

    state = AsyncValue.data(
      currentState.copyWith(
        currentIndex: nextIndex,
        isRevealed: false,
        intervalPreviews: nextPreviews,
        completedCount: incrementCompleted
            ? currentState.completedCount + 1
            : currentState.completedCount,
        quizOptions: nextOptions,
        clearSelectedOption: true,
      ),
    );
    if (nextCard == null) {
      unawaited(ref.read(autoSyncCoordinatorProvider).syncIfPending());
    }
  }

  Future<VocabTrackUiState> _buildSession({
    required Set<WordLevel> levels,
    required bool allowFreeReview,
  }) async {
    final vocabRepository = ref.read(vocabRepositoryProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final scheduler = ref.read(fsrsSchedulerUseCaseProvider);
    final config = ref.read(fsrsConfigProvider);
    final now = DateTime.now().toUtc();

    final wordsResult = await vocabRepository.getWordsByLevels(levels);
    final List<Word> words;
    switch (wordsResult) {
      case Ok(:final value):
        words = value;
      case Error(:final error):
        throw error;
    }

    _levelWordPool = List<Word>.unmodifiable(words);

    final progressMapResult = await progressRepository.getAllProgressMap();
    final Map<String, StudyProgress> progressMap;
    switch (progressMapResult) {
      case Ok(:final value):
        progressMap = value;
      case Error(:final error):
        throw error;
    }

    final dueCards = <VocabStudyCard>[];
    final unstudiedWords = <Word>[];
    final upcomingStudiedEntries = <(Word, StudyProgress)>[];
    final wrongEntries = <(Word, StudyProgress)>[];
    var totalUnstudiedCount = 0;
    var excludedWordCount = 0;

    for (final word in words) {
      final existingProgress = progressMap[word.id];
      if (existingProgress != null && existingProgress.isExcluded) {
        excludedWordCount += 1;
        if (_hideMasteredWords) {
          continue;
        }
      }
      if (existingProgress != null && _isWrongProgress(existingProgress)) {
        wrongEntries.add((word, existingProgress));
      }
      if (_onlyWrongWords) {
        continue;
      }
      if (existingProgress == null) {
        totalUnstudiedCount += 1;
        unstudiedWords.add(word);
      } else if (!existingProgress.dueAt.isAfter(now)) {
        final example = await _loadExampleSentence(word.exampleSentenceId);
        dueCards.add(
          VocabStudyCard(
            word: word,
            progress: existingProgress,
            exampleSentence: example,
          ),
        );
      } else {
        upcomingStudiedEntries.add((word, existingProgress));
      }
    }

    // 선택된 수준 범위의 신규 미학습 단어를 통째로 무작위 셔플해 출제합니다.
    final newCards = <VocabStudyCard>[];
    if (!_onlyWrongWords) {
      unstudiedWords.shuffle(math.Random());
      for (final word in unstudiedWords.take(config.dailyNewWordLimit)) {
        final example = await _loadExampleSentence(word.exampleSentenceId);
        newCards.add(
          VocabStudyCard(
            word: word,
            progress: StudyProgress.initial(wordId: word.id, now: now),
            exampleSentence: example,
          ),
        );
      }
    }

    final combinedQueue = <VocabStudyCard>[];
    if (_onlyWrongWords) {
      wrongEntries.sort((first, second) {
        final lapseDiff = second.$2.lapses.compareTo(first.$2.lapses);
        if (lapseDiff != 0) {
          return lapseDiff;
        }
        return first.$2.dueAt.compareTo(second.$2.dueAt);
      });
      for (final entry in wrongEntries.take(config.dailyReviewLimit)) {
        final example = await _loadExampleSentence(entry.$1.exampleSentenceId);
        combinedQueue.add(
          VocabStudyCard(
            word: entry.$1,
            progress: entry.$2,
            exampleSentence: example,
          ),
        );
      }
    } else {
      dueCards.sort(
        (first, second) => first.progress.dueAt.compareTo(second.progress.dueAt),
      );
      combinedQueue.addAll(dueCards.take(config.dailyReviewLimit));
      combinedQueue.addAll(newCards);

      // 복습 도래·미학습 단어가 모두 비었고 사용자가 추가 학습을 요청한 경우,
      // 가장 복습 예정일이 가까운 단어들을 자유 복습 배치로 제공합니다.
      if (combinedQueue.isEmpty &&
          allowFreeReview &&
          upcomingStudiedEntries.isNotEmpty) {
        upcomingStudiedEntries.sort(
          (first, second) => first.$2.dueAt.compareTo(second.$2.dueAt),
        );
        for (final entry in upcomingStudiedEntries.take(
          config.dailyNewWordLimit,
        )) {
          final example = await _loadExampleSentence(entry.$1.exampleSentenceId);
          combinedQueue.add(
            VocabStudyCard(
              word: entry.$1,
              progress: entry.$2,
              exampleSentence: example,
            ),
          );
        }
      }
    }

    final queue = List<VocabStudyCard>.unmodifiable(combinedQueue);
    final firstPreviews = queue.isEmpty
        ? const <ReviewRating, Duration>{}
        : scheduler.previewIntervals(
            current: queue.first.progress,
            reviewedAt: now,
          );
    final firstOptions =
        _studyMode == VocabStudyMode.multipleChoice && queue.isNotEmpty
        ? _buildQuizOptionsForCard(queue.first, seedOffset: 0)
        : const <VocabQuizOption>[];

    final remainingUnstudied = math.max(0, totalUnstudiedCount - newCards.length);

    return VocabTrackUiState(
      selectedLevels: Set<WordLevel>.unmodifiable(levels),
      onlyWrongWords: _onlyWrongWords,
      wrongWordCount: wrongEntries.length,
      hideMasteredWords: _hideMasteredWords,
      excludedWordCount: excludedWordCount,
      studyMode: _studyMode,
      queue: queue,
      currentIndex: 0,
      isRevealed: false,
      intervalPreviews: firstPreviews,
      completedCount: 0,
      quizOptions: firstOptions,
      selectedOptionIndex: null,
      remainingUnstudiedCount: remainingUnstudied,
      totalWordsInLevels: words.length,
    );
  }

  /// 가장 최근 평가가 오답(`Again`)이어서 재학습 대기 중인 미해결 오답인지 판별합니다.
  ///
  /// 다시 풀어 정답(`review` 상태 복귀)으로 통과하면 오답 복습 목록에서 졸업합니다.
  bool _isWrongProgress(StudyProgress progress) {
    return progress.state == FsrsState.relearning ||
        (progress.state == FsrsState.learning && progress.lapses > 0);
  }

  List<VocabQuizOption> _buildQuizOptionsForCard(
    VocabStudyCard card, {
    required int seedOffset,
  }) {
    final correctLabel = _formatPrimaryMeaning(card.word);
    final options = <VocabQuizOption>[
      VocabQuizOption(
        wordId: card.word.id,
        label: correctLabel,
        isCorrect: true,
      ),
    ];
    final usedLabels = <String>{correctLabel};

    final candidates = _levelWordPool
        .where((candidate) => candidate.id != card.word.id && candidate.senses.isNotEmpty)
        .toList();
    final random = math.Random(card.word.id.hashCode ^ (seedOffset * 31));
    candidates.shuffle(random);

    for (final distractor in candidates) {
      if (options.length >= _multipleChoiceOptionCount) {
        break;
      }
      final distractorLabel = _formatPrimaryMeaning(distractor);
      if (usedLabels.add(distractorLabel)) {
        options.add(
          VocabQuizOption(
            wordId: distractor.id,
            label: distractorLabel,
            isCorrect: false,
          ),
        );
      }
    }

    options.shuffle(random);
    return List<VocabQuizOption>.unmodifiable(options);
  }

  String _formatPrimaryMeaning(Word word) {
    if (word.senses.isEmpty) {
      return word.headword;
    }
    return word.senses
        .take(2)
        .map((sense) => sense.koreanMeaning)
        .join(' · ');
  }

  Future<GrammarSentence?> _loadExampleSentence(String? sentenceId) async {
    if (sentenceId == null) {
      return null;
    }
    final result = await ref
        .read(grammarRepositoryProvider)
        .getSentenceById(sentenceId);
    return switch (result) {
      Ok(:final value) => value,
      Error() => null,
    };
  }
}
