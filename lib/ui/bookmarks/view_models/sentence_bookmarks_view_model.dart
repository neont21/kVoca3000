import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 북마크 구문장 목록 화면의 불변 UI 상태 스냅샷입니다.
@immutable
final class SentenceBookmarksUiState {
  /// [SentenceBookmarksUiState] 인스턴스를 생성합니다.
  const SentenceBookmarksUiState({
    required this.allSentences,
    this.searchQuery = '',
    this.categoryFilter,
  });

  /// 북마크된 전체 구문 문장 목록.
  final List<GrammarSentence> allSentences;

  /// 실시간 영어 구문·한국어 해석·문법 항목 검색어.
  final String searchQuery;

  /// 선택된 문법 카테고리 필터 (`null`이면 전체).
  final GrammarCategory? categoryFilter;

  /// 문법 카테고리별 북마크 구문 수 요약.
  Map<GrammarCategory, int> get categoryCounts {
    final counts = <GrammarCategory, int>{};
    for (final sentence in allSentences) {
      counts[sentence.grammarCategory] =
          (counts[sentence.grammarCategory] ?? 0) + 1;
    }
    return counts;
  }

  /// 검색어와 카테고리 필터가 적용된 구문 목록.
  List<GrammarSentence> get filteredSentences {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return allSentences
        .where((sentence) {
          if (categoryFilter != null &&
              sentence.grammarCategory != categoryFilter) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          return sentence.englishText.toLowerCase().contains(normalizedQuery) ||
              sentence.koreanTranslation.toLowerCase().contains(
                normalizedQuery,
              ) ||
              sentence.curriculumFormName.toLowerCase().contains(
                normalizedQuery,
              );
        })
        .toList(growable: false);
  }

  /// 변경된 필드만 반영한 새 불변 복사본을 반환합니다.
  SentenceBookmarksUiState copyWith({
    List<GrammarSentence>? allSentences,
    String? searchQuery,
    GrammarCategory? categoryFilter,
    bool clearCategoryFilter = false,
  }) {
    return SentenceBookmarksUiState(
      allSentences: allSentences ?? this.allSentences,
      searchQuery: searchQuery ?? this.searchQuery,
      categoryFilter: clearCategoryFilter
          ? null
          : (categoryFilter ?? this.categoryFilter),
    );
  }
}

/// 북마크 구문장 목록·검색·카테고리 필터링·해제를 조율하는 [AsyncNotifierProvider]입니다.
final AsyncNotifierProvider<
  SentenceBookmarksViewModel,
  SentenceBookmarksUiState
>
sentenceBookmarksViewModelProvider =
    AsyncNotifierProvider<SentenceBookmarksViewModel, SentenceBookmarksUiState>(
      SentenceBookmarksViewModel.new,
    );

/// 북마크된 구문 목록을 조회·검색·필터링하고 북마크 해제를 처리하는 ViewModel입니다.
final class SentenceBookmarksViewModel
    extends AsyncNotifier<SentenceBookmarksUiState> {
  @override
  Future<SentenceBookmarksUiState> build() async {
    final bookmarkedIds = await _resolveBookmarkedSentenceIds();

    final sentencesResult = await ref
        .read(grammarRepositoryProvider)
        .getSentencesByCategories(const <GrammarCategory>{});
    final allSentences = switch (sentencesResult) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };

    final bookmarkedSentences = allSentences
        .where((sentence) => bookmarkedIds.contains(sentence.id))
        .toList(growable: false);

    final previous = state.value;
    final previousFilter = previous?.categoryFilter;
    final hasMatchingFilter =
        previousFilter != null &&
        bookmarkedSentences.any(
          (sentence) => sentence.grammarCategory == previousFilter,
        );

    return SentenceBookmarksUiState(
      allSentences: List<GrammarSentence>.unmodifiable(bookmarkedSentences),
      searchQuery: previous?.searchQuery ?? '',
      categoryFilter: hasMatchingFilter ? previousFilter : null,
    );
  }

  /// 실시간 검색어를 갱신합니다.
  void setSearchQuery(String query) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData<SentenceBookmarksUiState>(
      current.copyWith(searchQuery: query),
    );
  }

  /// 문법 카테고리 필터를 변경합니다 (`null`이면 전체).
  void setCategoryFilter(GrammarCategory? category) {
    final current = state.value;
    if (current == null) {
      return;
    }
    state = AsyncData<SentenceBookmarksUiState>(
      current.copyWith(
        categoryFilter: category,
        clearCategoryFilter: category == null,
      ),
    );
  }

  /// 특정 구문 문장의 북마크를 저장하거나 해제합니다.
  Future<void> setSentenceBookmarked({
    required String sentenceId,
    required bool isBookmarked,
  }) async {
    final saveResult = await ref
        .read(bookmarkRepositoryProvider)
        .setBookmarked(
          itemType: BookmarkItemType.sentence,
          itemId: sentenceId,
          isBookmarked: isBookmarked,
        );
    switch (saveResult) {
      case Ok():
        ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();
        ref.invalidateSelf();
      case Error(:final error):
        throw error;
    }
  }

  Future<Set<String>> _resolveBookmarkedSentenceIds() async {
    final watched = ref.watch(bookmarkedSentenceIdsStreamProvider);
    if (watched.hasValue) {
      return watched.value!;
    }
    final fallback = await ref
        .read(bookmarkRepositoryProvider)
        .getActiveIdsByType(BookmarkItemType.sentence);
    return switch (fallback) {
      Ok(:final value) => value,
      Error(:final error) => throw error,
    };
  }
}
