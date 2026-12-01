import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// Track 1 단어 학습 상태를 제공하는 수동 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<VocabTrackViewModel, VocabTrackUiState>
vocabTrackViewModelProvider =
    AsyncNotifierProvider<VocabTrackViewModel, VocabTrackUiState>(
      VocabTrackViewModel.new,
    );

/// Track 1 수준별 필터링, 복습 큐 구성 및 FSRS-5 평점 제출을 관리하는 ViewModel입니다.
final class VocabTrackViewModel extends AsyncNotifier<VocabTrackUiState> {
  Set<WordLevel> _selectedLevels = WordLevel.values.toSet();

  @override
  Future<VocabTrackUiState> build() async {
    return _buildSession(_selectedLevels);
  }

  /// 수준 범위 필터 [level]을 토글하고 세션을 재구성합니다.
  ///
  /// 최소 1개 이상의 수준이 항상 선택되도록 마지막 남은 필터 해제는 무시합니다.
  Future<void> toggleLevelFilter(WordLevel level) async {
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
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _buildSession(_selectedLevels));
  }

  /// 현재 플래시카드의 뒷면(뜻·예문·평점 버튼)을 공개합니다.
  void revealAnswer() {
    final currentState = state.value;
    if (currentState == null || currentState.isRevealed) {
      return;
    }
    state = AsyncValue.data(currentState.copyWith(isRevealed: true));
  }

  /// 현재 카드에 FSRS-5 평점 [rating]을 적용해 저장하고 다음 카드로 진행합니다.
  Future<void> submitRating(ReviewRating rating) async {
    final currentState = state.value;
    final currentCard = currentState?.currentCard;
    if (currentState == null || currentCard == null) {
      return;
    }

    final scheduler = ref.read(fsrsSchedulerUseCaseProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final now = DateTime.now().toUtc();

    final updatedProgress = scheduler.reviewCard(
      current: currentCard.progress,
      rating: rating,
      reviewedAt: now,
    );

    final saveResult = await progressRepository.saveProgress(updatedProgress);
    switch (saveResult) {
      case Ok():
        break;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return;
    }

    final nextIndex = currentState.currentIndex + 1;
    final nextCard = nextIndex < currentState.queue.length
        ? currentState.queue[nextIndex]
        : null;
    final nextPreviews = nextCard == null
        ? const <ReviewRating, Duration>{}
        : scheduler.previewIntervals(current: nextCard.progress, reviewedAt: now);

    state = AsyncValue.data(
      currentState.copyWith(
        currentIndex: nextIndex,
        isRevealed: false,
        intervalPreviews: nextPreviews,
        completedCount: currentState.completedCount + 1,
      ),
    );
  }

  /// 현재 수준 필터 기준으로 세션을 새로고침합니다.
  Future<void> reloadSession() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _buildSession(_selectedLevels));
  }

  Future<VocabTrackUiState> _buildSession(Set<WordLevel> levels) async {
    final vocabRepository = ref.read(vocabRepositoryProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final grammarRepository = ref.read(grammarRepositoryProvider);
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

    final progressMapResult = await progressRepository.getAllProgressMap();
    final Map<String, StudyProgress> progressMap;
    switch (progressMapResult) {
      case Ok(:final value):
        progressMap = value;
      case Error(:final error):
        throw error;
    }

    final dueCards = <VocabStudyCard>[];
    final newCards = <VocabStudyCard>[];

    for (final word in words) {
      final existingProgress = progressMap[word.id];
      if (existingProgress == null) {
        if (newCards.length < config.dailyNewWordLimit) {
          final example = await _loadExampleSentence(
            grammarRepository: grammarRepository,
            sentenceId: word.exampleSentenceId,
          );
          newCards.add(
            VocabStudyCard(
              word: word,
              progress: StudyProgress.initial(wordId: word.id, now: now),
              exampleSentence: example,
            ),
          );
        }
      } else if (!existingProgress.dueAt.isAfter(now)) {
        final example = await _loadExampleSentence(
          grammarRepository: grammarRepository,
          sentenceId: word.exampleSentenceId,
        );
        dueCards.add(
          VocabStudyCard(
            word: word,
            progress: existingProgress,
            exampleSentence: example,
          ),
        );
      }
    }

    dueCards.sort(
      (first, second) => first.progress.dueAt.compareTo(second.progress.dueAt),
    );
    final limitedDueCards = dueCards.take(config.dailyReviewLimit);
    final queue = List<VocabStudyCard>.unmodifiable(<VocabStudyCard>[
      ...limitedDueCards,
      ...newCards,
    ]);

    final firstPreviews = queue.isEmpty
        ? const <ReviewRating, Duration>{}
        : scheduler.previewIntervals(
            current: queue.first.progress,
            reviewedAt: now,
          );

    return VocabTrackUiState(
      selectedLevels: Set<WordLevel>.unmodifiable(levels),
      queue: queue,
      currentIndex: 0,
      isRevealed: false,
      intervalPreviews: firstPreviews,
      completedCount: 0,
    );
  }

  Future<GrammarSentence?> _loadExampleSentence({
    required dynamic grammarRepository,
    required String? sentenceId,
  }) async {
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
