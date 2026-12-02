import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 수준([WordLevel])별 사전순 어휘 목록 상태를 제공하는 수동 family [AsyncNotifierProvider]입니다.
final vocabListViewModelProvider =
    AsyncNotifierProvider.family<VocabListViewModel, VocabListUiState, WordLevel>(
      VocabListViewModel.new,
    );

/// 단일 수준 어휘 목록의 사전순 정렬, 검색, 이해도 필터링 및 개별 단어 이해도 변경을 관리하는 ViewModel입니다.
final class VocabListViewModel extends AsyncNotifier<VocabListUiState> {
  /// 탐색할 어휘 수준 [level]을 주입받아 [VocabListViewModel]을 생성합니다.
  VocabListViewModel(this.level);

  /// 현재 ViewModel이 담당하는 어휘 권장 수준.
  final WordLevel level;

  @override
  Future<VocabListUiState> build() async {
    // 다른 화면(Track 1 등)에서 진도가 갱신되면 목록의 이해도 배지도 자동 동기화합니다.
    ref.listen(studyProgressStreamProvider, (previous, next) {
      if (previous == null || !next.hasValue) {
        return;
      }
      final currentState = state.value;
      final latestProgressMap = next.value;
      if (currentState == null || latestProgressMap == null) {
        return;
      }
      final updatedItems = currentState.allItems
          .map(
            (item) => VocabListItem(
              word: item.word,
              progress: latestProgressMap[item.word.id],
            ),
          )
          .toList(growable: false);
      state = AsyncValue.data(
        currentState.copyWith(
          allItems: List<VocabListItem>.unmodifiable(updatedItems),
        ),
      );
    });

    return _loadLevelWords();
  }

  /// 영단어 또는 한국어 뜻 검색어를 갱신합니다.
  void setSearchQuery(String query) {
    final currentState = state.value;
    if (currentState == null || currentState.searchQuery == query) {
      return;
    }
    state = AsyncValue.data(currentState.copyWith(searchQuery: query));
  }

  /// 이해도 상태 필터를 변경합니다 (`null` 전달 시 전체 표시).
  void setStatusFilter(WordMasteryStatus? filter) {
    final currentState = state.value;
    if (currentState == null || currentState.statusFilter == filter) {
      return;
    }
    state = AsyncValue.data(
      currentState.copyWith(
        statusFilter: filter,
        clearStatusFilter: filter == null,
      ),
    );
  }

  /// 단어 상세 시트에서 표시할 연결 예문을 조회합니다.
  Future<GrammarSentence?> loadExampleSentence(String? sentenceId) async {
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

  /// 단어 상세 시트에서 사용자가 선택한 이해도([rating])를 FSRS-5 진도에 즉시 저장합니다.
  ///
  /// - [ReviewRating.easy] 선택 시 `확실함` 상태(`isExcluded: true`)로 표시합니다.
  /// - [ReviewRating.again] 선택 시 `오답` 상태(`isExcluded: false`)로 표시합니다.
  /// - [ReviewRating.hard]/[ReviewRating.good] 선택 시 `학습 중` 상태(`isExcluded: false`)로 표시합니다.
  Future<VocabListItem?> updateWordMastery({
    required VocabListItem item,
    required ReviewRating rating,
  }) async {
    final scheduler = ref.read(fsrsSchedulerUseCaseProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);
    final now = DateTime.now().toUtc();

    final baseProgress =
        item.progress ?? StudyProgress.initial(wordId: item.word.id, now: now);
    final reviewed = scheduler.reviewCard(
      current: baseProgress,
      rating: rating,
      reviewedAt: now,
    );
    final updatedProgress = reviewed.copyWith(
      repetitions: reviewed.repetitions == 0 ? 1 : reviewed.repetitions,
      isExcluded: rating == ReviewRating.easy,
    );

    final saveResult = await progressRepository.saveProgress(updatedProgress);
    switch (saveResult) {
      case Ok():
        final updatedItem = VocabListItem(
          word: item.word,
          progress: updatedProgress,
        );
        final currentState = state.value;
        if (currentState != null) {
          final nextItems = currentState.allItems
              .map(
                (existing) =>
                    existing.word.id == item.word.id ? updatedItem : existing,
              )
              .toList(growable: false);
          state = AsyncValue.data(
            currentState.copyWith(
              allItems: List<VocabListItem>.unmodifiable(nextItems),
            ),
          );
        }
        return updatedItem;
      case Error(:final error, :final stackTrace):
        state = AsyncValue.error(error, stackTrace ?? StackTrace.current);
        return null;
    }
  }

  /// 목록 데이터를 수동으로 다시 불러옵니다.
  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(_loadLevelWords);
  }

  Future<VocabListUiState> _loadLevelWords() async {
    final vocabRepository = ref.read(vocabRepositoryProvider);
    final progressRepository = ref.read(studyProgressRepositoryProvider);

    final wordsResult = await vocabRepository.getWordsByLevels(<WordLevel>{
      level,
    });
    final List<Word> words;
    switch (wordsResult) {
      case Ok(:final value):
        words = List<Word>.of(value);
      case Error(:final error):
        throw error;
    }

    words.sort(
      (first, second) =>
          first.headword.toLowerCase().compareTo(second.headword.toLowerCase()),
    );

    final progressMapResult = await progressRepository.getAllProgressMap();
    final Map<String, StudyProgress> progressMap;
    switch (progressMapResult) {
      case Ok(:final value):
        progressMap = value;
      case Error(:final error):
        throw error;
    }

    final items = words
        .map((word) => VocabListItem(word: word, progress: progressMap[word.id]))
        .toList(growable: false);

    return VocabListUiState(
      level: level,
      allItems: List<VocabListItem>.unmodifiable(items),
      searchQuery: '',
      statusFilter: null,
    );
  }
}
