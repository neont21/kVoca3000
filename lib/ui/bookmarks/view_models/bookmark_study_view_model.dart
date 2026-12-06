import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 북마크 단어 집중 복습 세션의 불변 UI 상태 스냅샷입니다.
@immutable
final class BookmarkStudyUiState {
  /// [BookmarkStudyUiState] 인스턴스를 생성합니다.
  const BookmarkStudyUiState({
    required this.studyMode,
    required this.queue,
    required this.currentIndex,
    required this.isRevealed,
    required this.quizOptions,
    required this.selectedOptionIndex,
    required this.intervalPreviews,
    required this.completedCount,
  });

  /// 현재 복습 모드 (플래시카드 또는 4지선다 퀴즈).
  final VocabStudyMode studyMode;

  /// 북마크 단어들로 구성된 복습 카드 대기열.
  final List<VocabStudyCard> queue;

  /// 현재 카드 인덱스.
  final int currentIndex;

  /// 플래시카드 뒷면 공개 여부.
  final bool isRevealed;

  /// 4지선다 보기 목록.
  final List<VocabQuizOption> quizOptions;

  /// 사용자가 선택한 보기 인덱스 (미응답 시 `null`).
  final int? selectedOptionIndex;

  /// FSRS-5 4단계 평점별 예상 복습 간격 미리보기.
  final Map<ReviewRating, Duration> intervalPreviews;

  /// 이번 북마크 복습 세션에서 완료한 카드 수.
  final int completedCount;

  /// 현재 학습 중인 카드 (완료 시 `null`).
  VocabStudyCard? get currentCard =>
      currentIndex < queue.length ? queue[currentIndex] : null;

  /// 4지선다 보기 응답 여부.
  bool get hasAnsweredQuiz => selectedOptionIndex != null;

  /// 4지선다 선택 보기가 정답인지 여부.
  bool get isSelectedOptionCorrect =>
      selectedOptionIndex != null &&
      selectedOptionIndex! >= 0 &&
      selectedOptionIndex! < quizOptions.length &&
      quizOptions[selectedOptionIndex!].isCorrect;

  /// 변경된 필드만 반영한 새 불변 복사본을 반환합니다.
  BookmarkStudyUiState copyWith({
    List<VocabStudyCard>? queue,
    int? currentIndex,
    bool? isRevealed,
    List<VocabQuizOption>? quizOptions,
    int? selectedOptionIndex,
    bool clearSelectedOption = false,
    Map<ReviewRating, Duration>? intervalPreviews,
    int? completedCount,
  }) {
    return BookmarkStudyUiState(
      studyMode: studyMode,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isRevealed: isRevealed ?? this.isRevealed,
      quizOptions: quizOptions ?? this.quizOptions,
      selectedOptionIndex: clearSelectedOption
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      intervalPreviews: intervalPreviews ?? this.intervalPreviews,
      completedCount: completedCount ?? this.completedCount,
    );
  }
}

/// 북마크 단어 집중 복습 세션(플래시카드 / 4지선다 퀴즈) ViewModel Provider입니다.
final bookmarkStudyViewModelProvider =
    AsyncNotifierProvider.family<
      BookmarkStudyViewModel,
      BookmarkStudyUiState,
      VocabStudyMode
    >(BookmarkStudyViewModel.new);

/// 북마크된 단어만 대상으로 정규 세션과 독립된 집중 복습을 수행하는 ViewModel입니다.
final class BookmarkStudyViewModel extends AsyncNotifier<BookmarkStudyUiState> {
  /// 복습 모드([arg])로 [BookmarkStudyViewModel]을 생성합니다.
  BookmarkStudyViewModel(this.arg);

  /// 세션 실행 모드 (`flashcard` 또는 `multipleChoice`).
  final VocabStudyMode arg;

  final math.Random _random = math.Random();
  List<Word> _allWordsPool = const <Word>[];

  @override
  Future<BookmarkStudyUiState> build() async {
    return _buildSession();
  }

  /// 플래시카드 뒷면(뜻과 예문)을 공개합니다.
  void revealAnswer() {
    final current = state.value;
    if (current == null || current.currentCard == null) {
      return;
    }
    state = AsyncData<BookmarkStudyUiState>(current.copyWith(isRevealed: true));
  }

  /// 플래시카드 모드에서 FSRS-5 평점을 제출하고 다음 북마크 단어로 이동합니다.
  Future<void> submitRating(ReviewRating rating) async {
    final current = state.value;
    final card = current?.currentCard;
    if (current == null || card == null) {
      return;
    }
    await _persistReview(card: card, rating: rating);
    _advanceToNextCard(current);
  }

  /// 4지선다 퀴즈에서 보기를 선택합니다. 오답 시 즉시 `again`으로 기록합니다.
  Future<void> selectQuizOption(int optionIndex) async {
    final current = state.value;
    final card = current?.currentCard;
    if (current == null ||
        card == null ||
        current.hasAnsweredQuiz ||
        optionIndex < 0 ||
        optionIndex >= current.quizOptions.length) {
      return;
    }

    final isCorrect = current.quizOptions[optionIndex].isCorrect;
    state = AsyncData<BookmarkStudyUiState>(
      current.copyWith(selectedOptionIndex: optionIndex),
    );
    if (!isCorrect) {
      await _persistReview(card: card, rating: ReviewRating.again);
    }
  }

  /// 4지선다 정답 확인 후 체감 난이도를 FSRS-5 진도에 반영하고 다음 카드로 이동합니다.
  Future<void> confirmCorrectQuizConfidence(ReviewRating rating) async {
    final current = state.value;
    final card = current?.currentCard;
    if (current == null || card == null || !current.isSelectedOptionCorrect) {
      return;
    }
    await _persistReview(card: card, rating: rating);
    _advanceToNextCard(current);
  }

  /// 4지선다 오답 해설 확인 후 다음 북마크 단어로 이동합니다.
  void moveToNextCardAfterQuiz() {
    final current = state.value;
    if (current == null || !current.hasAnsweredQuiz) {
      return;
    }
    _advanceToNextCard(current);
  }

  /// 북마크 복습 세션을 처음부터 다시 시작합니다.
  Future<void> restartSession() async {
    state = const AsyncLoading<BookmarkStudyUiState>();
    state = await AsyncValue.guard(_buildSession);
  }

  Future<BookmarkStudyUiState> _buildSession() async {
    final now = DateTime.now().toUtc();
    final bookmarkIdsResult = await ref
        .read(bookmarkRepositoryProvider)
        .getActiveIdsByType(BookmarkItemType.word);
    final bookmarkedIds = switch (bookmarkIdsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final wordsResult = await ref
        .read(vocabRepositoryProvider)
        .getWordsByLevels(WordLevel.values.toSet());
    _allWordsPool = switch (wordsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final progressResult = await ref
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    final progressMap = switch (progressResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final bookmarkedWords = _allWordsPool
        .where((word) => bookmarkedIds.contains(word.id))
        .toList(growable: true)
      ..shuffle(_random);

    final queue = <VocabStudyCard>[];
    for (final word in bookmarkedWords) {
      final progress =
          progressMap[word.id] ??
          StudyProgress.initial(wordId: word.id, now: now);
      final exampleSentence = await _loadExampleSentence(
        word.exampleSentenceId,
      );
      queue.add(
        VocabStudyCard(
          word: word,
          progress: progress,
          exampleSentence: exampleSentence,
        ),
      );
    }

    final firstCard = queue.isEmpty ? null : queue.first;
    return BookmarkStudyUiState(
      studyMode: arg,
      queue: List<VocabStudyCard>.unmodifiable(queue),
      currentIndex: 0,
      isRevealed: false,
      quizOptions: firstCard == null
          ? const <VocabQuizOption>[]
          : _buildQuizOptions(firstCard.word),
      selectedOptionIndex: null,
      intervalPreviews: firstCard == null
          ? const <ReviewRating, Duration>{}
          : ref
                .read(fsrsSchedulerUseCaseProvider)
                .previewIntervals(current: firstCard.progress, reviewedAt: now),
      completedCount: 0,
    );
  }

  Future<void> _persistReview({
    required VocabStudyCard card,
    required ReviewRating rating,
  }) async {
    final now = DateTime.now().toUtc();
    final updatedProgress = ref
        .read(fsrsSchedulerUseCaseProvider)
        .reviewCard(current: card.progress, rating: rating, reviewedAt: now)
        .copyWith(isExcluded: rating == ReviewRating.easy);

    final saveResult = await ref
        .read(studyProgressRepositoryProvider)
        .saveProgress(updatedProgress);
    switch (saveResult) {
      case Ok():
        break;
      case Error(:final error):
        throw error;
    }

    final activityResult = await ref
        .read(userActivityRepositoryProvider)
        .recordStudyActivity(studiedAt: now, vocabDelta: 1);
    switch (activityResult) {
      case Ok():
        break;
      case Error():
        // 학습 진도는 저장 완료되었으므로 일일 로그 실패가 세션을 중단하지 않도록 합니다.
        break;
    }
    ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();
  }

  void _advanceToNextCard(BookmarkStudyUiState current) {
    unawaited(ref.read(ttsServiceProvider).stop());
    final nextIndex = current.currentIndex + 1;
    final nextCard = nextIndex < current.queue.length
        ? current.queue[nextIndex]
        : null;
    final now = DateTime.now().toUtc();

    state = AsyncData<BookmarkStudyUiState>(
      current.copyWith(
        currentIndex: nextIndex,
        isRevealed: false,
        clearSelectedOption: true,
        quizOptions: nextCard == null
            ? const <VocabQuizOption>[]
            : _buildQuizOptions(nextCard.word),
        intervalPreviews: nextCard == null
            ? const <ReviewRating, Duration>{}
            : ref
                  .read(fsrsSchedulerUseCaseProvider)
                  .previewIntervals(
                    current: nextCard.progress,
                    reviewedAt: now,
                  ),
        completedCount: current.completedCount + 1,
      ),
    );
    if (nextCard == null) {
      unawaited(ref.read(autoSyncCoordinatorProvider).syncIfPending());
    }
  }

  Future<GrammarSentence?> _loadExampleSentence(String? sentenceId) async {
    if (sentenceId == null || sentenceId.isEmpty) {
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

  List<VocabQuizOption> _buildQuizOptions(Word targetWord) {
    final correctLabel = _formatMeaningLabel(targetWord);
    final distractors = _allWordsPool
        .where(
          (candidate) =>
              candidate.id != targetWord.id &&
              _formatMeaningLabel(candidate) != correctLabel,
        )
        .toList(growable: true)
      ..shuffle(_random);

    final options = <VocabQuizOption>[
      VocabQuizOption(
        wordId: targetWord.id,
        label: correctLabel,
        isCorrect: true,
      ),
      for (final distractor in distractors.take(3))
        VocabQuizOption(
          wordId: distractor.id,
          label: _formatMeaningLabel(distractor),
          isCorrect: false,
        ),
    ]..shuffle(_random);
    return List<VocabQuizOption>.unmodifiable(options);
  }

  static String _formatMeaningLabel(Word word) {
    if (word.senses.isEmpty) {
      return word.headword;
    }
    return word.senses
        .take(2)
        .map((sense) => sense.koreanMeaning)
        .join(', ');
  }
}
