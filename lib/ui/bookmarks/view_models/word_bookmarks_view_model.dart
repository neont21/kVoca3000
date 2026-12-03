import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 북마크 단어장 화면의 불변 UI 상태 스냅샷입니다.
@immutable
final class WordBookmarksUiState {
  /// [WordBookmarksUiState] 인스턴스를 생성합니다.
  const WordBookmarksUiState({
    required this.allItems,
    this.searchQuery = '',
    this.statusFilter,
  });

  /// 북마크된 전체 단어 항목 목록 (사전순 정렬).
  final List<VocabListItem> allItems;

  /// 실시간 영단어·한국어 뜻 검색어.
  final String searchQuery;

  /// 선택된 이해도 필터 (`null`이면 전체).
  final WordMasteryStatus? statusFilter;

  /// 이해도별 북마크 단어 수 요약.
  Map<WordMasteryStatus, int> get statusCounts {
    final counts = <WordMasteryStatus, int>{
      for (final status in WordMasteryStatus.values) status: 0,
    };
    for (final item in allItems) {
      counts[item.masteryStatus] = (counts[item.masteryStatus] ?? 0) + 1;
    }
    return counts;
  }

  /// 검색어와 이해도 필터가 적용된 단어 목록.
  List<VocabListItem> get filteredItems {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return allItems
        .where((item) {
          if (statusFilter != null && item.masteryStatus != statusFilter) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          if (item.word.headword.toLowerCase().contains(normalizedQuery)) {
            return true;
          }
          return item.word.senses.any(
            (sense) =>
                sense.koreanMeaning.toLowerCase().contains(normalizedQuery),
          );
        })
        .toList(growable: false);
  }

  /// 변경된 필드만 반영한 새 불변 복사본을 반환합니다.
  WordBookmarksUiState copyWith({
    List<VocabListItem>? allItems,
    String? searchQuery,
    WordMasteryStatus? statusFilter,
    bool clearStatusFilter = false,
  }) {
    return WordBookmarksUiState(
      allItems: allItems ?? this.allItems,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
    );
  }
}

/// 북마크 단어장 목록·검색·이해도 변경·북마크 해제를 조율하는 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<WordBookmarksViewModel, WordBookmarksUiState>
wordBookmarksViewModelProvider =
    AsyncNotifierProvider<WordBookmarksViewModel, WordBookmarksUiState>(
      WordBookmarksViewModel.new,
    );

/// 북마크된 단어 목록을 실시간으로 관찰하고 상세 조회 및 이해도 갱신을 처리하는 ViewModel입니다.
final class WordBookmarksViewModel extends AsyncNotifier<WordBookmarksUiState> {
  @override
  Future<WordBookmarksUiState> build() async {
    final bookmarkedIds = await _resolveBookmarkedWordIds();
    final progressMap = await _resolveProgressMap();

    final wordsResult = await ref
        .read(vocabRepositoryProvider)
        .getWordsByLevels(WordLevel.values.toSet());
    final allWords = switch (wordsResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final items = allWords
        .where((word) => bookmarkedIds.contains(word.id))
        .map(
          (word) => VocabListItem(word: word, progress: progressMap[word.id]),
        )
        .toList(growable: false)
      ..sort(
        (first, second) => first.word.headword.toLowerCase().compareTo(
          second.word.headword.toLowerCase(),
        ),
      );

    final previous = state.value;
    return WordBookmarksUiState(
      allItems: List<VocabListItem>.unmodifiable(items),
      searchQuery: previous?.searchQuery ?? '',
      statusFilter: previous?.statusFilter,
    );
  }

  /// 실시간 검색어를 갱신합니다.
  void setSearchQuery(String query) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData<WordBookmarksUiState>(
      current.copyWith(searchQuery: query),
    );
  }

  /// 이해도 상태 필터를 변경합니다 (`null`이면 전체).
  void setStatusFilter(WordMasteryStatus? status) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData<WordBookmarksUiState>(
      current.copyWith(statusFilter: status, clearStatusFilter: status == null),
    );
  }

  /// 특정 단어의 북마크를 저장하거나 해제합니다.
  Future<void> setWordBookmarked({
    required String wordId,
    required bool isBookmarked,
  }) async {
    final saveResult = await ref
        .read(bookmarkRepositoryProvider)
        .setBookmarked(
          itemType: BookmarkItemType.word,
          itemId: wordId,
          isBookmarked: isBookmarked,
        );
    switch (saveResult) {
      case Ok():
        break;
      case Error():
        // 스트림 갱신 실패 시에도 UI 예외를 전파하지 않고 현재 상태를 유지합니다.
        break;
    }
  }

  /// 단어 상세 시트에서 연결된 예문을 조회합니다.
  Future<GrammarSentence?> loadExampleSentence(String? sentenceId) async {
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

  /// 단어 상세 시트에서 선택한 이해도 평점을 FSRS-5 진도에 즉시 저장합니다.
  Future<VocabListItem?> updateWordMastery({
    required VocabListItem item,
    required ReviewRating rating,
  }) async {
    final now = DateTime.now().toUtc();
    final currentProgress =
        item.progress ?? StudyProgress.initial(wordId: item.word.id, now: now);
    final reviewed = ref
        .read(fsrsSchedulerUseCaseProvider)
        .reviewCard(current: currentProgress, rating: rating, reviewedAt: now);
    final updatedProgress = reviewed.copyWith(
      repetitions: reviewed.repetitions == 0 ? 1 : reviewed.repetitions,
      isExcluded: rating == ReviewRating.easy,
    );

    final saveResult = await ref
        .read(studyProgressRepositoryProvider)
        .saveProgress(updatedProgress);
    switch (saveResult) {
      case Ok():
        return VocabListItem(word: item.word, progress: updatedProgress);
      case Error():
        return null;
    }
  }

  Future<Set<String>> _resolveBookmarkedWordIds() async {
    final watched = ref.watch(bookmarkedWordIdsStreamProvider);
    if (watched.hasValue) {
      return watched.value!;
    }
    final fallback = await ref
        .read(bookmarkRepositoryProvider)
        .getActiveIdsByType(BookmarkItemType.word);
    return switch (fallback) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
  }

  Future<Map<String, StudyProgress>> _resolveProgressMap() async {
    final watched = ref.watch(studyProgressStreamProvider);
    if (watched.hasValue) {
      return watched.value!;
    }
    final fallback = await ref
        .read(studyProgressRepositoryProvider)
        .getAllProgressMap();
    return switch (fallback) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
  }
}
