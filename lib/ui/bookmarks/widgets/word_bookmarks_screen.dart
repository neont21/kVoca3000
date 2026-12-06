import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/word_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/level_badge.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/mastery_status_badge.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/word_detail_sheet.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 북마크한 단어를 모아보고 검색·상세 확인·집중 복습을 시작하는 북마크 단어장 화면입니다.
final class WordBookmarksScreen extends ConsumerStatefulWidget {
  /// [WordBookmarksScreen] 인스턴스를 생성합니다.
  const WordBookmarksScreen({super.key});

  @override
  ConsumerState<WordBookmarksScreen> createState() =>
      _WordBookmarksScreenState();
}

final class _WordBookmarksScreenState
    extends ConsumerState<WordBookmarksScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarksState = ref.watch(wordBookmarksViewModelProvider);
    final totalCount = bookmarksState.value?.allItems.length;
    final titleText = totalCount == null
        ? '북마크 단어장'
        : '북마크 단어장 ($totalCount)';

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: bookmarksState.when(
        loading: () => const LoadingStateView(message: '북마크 단어장을 불러오는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '북마크 단어장을 불러오는 중 오류가 발생했습니다.',
          onRetry: () => ref.invalidate(wordBookmarksViewModelProvider),
        ),
        data: (uiState) => _WordBookmarksBody(
          uiState: uiState,
          searchController: _searchController,
        ),
      ),
    );
  }
}

final class _WordBookmarksBody extends ConsumerWidget {
  const _WordBookmarksBody({
    required this.uiState,
    required this.searchController,
  });

  final WordBookmarksUiState uiState;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (uiState.allItems.isEmpty) {
      return const EmptyStateView(
        icon: Icons.bookmark_border_rounded,
        title: '저장된 단어가 없습니다',
        subtitle: '단어 학습이나 수준별 어휘 목록에서\n헷갈리는 단어를 북마크해 보세요.',
      );
    }

    final notifier = ref.read(wordBookmarksViewModelProvider.notifier);
    final filteredItems = uiState.filteredItems;
    final counts = uiState.statusCounts;

    return AdaptiveContentContainer(
      maxWidth: AdaptiveBreakpoints.listContentMaxWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spacingLarge,
            AppDimensions.spacingSmall,
            AppDimensions.spacingLarge,
            AppDimensions.spacingSmall,
          ),
          child: Semantics(
            label: '북마크 단어 검색',
            child: TextField(
              controller: searchController,
              onChanged: notifier.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '북마크한 영단어 또는 뜻 검색',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: uiState.searchQuery.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          searchController.clear();
                          notifier.setSearchQuery('');
                        },
                        icon: const Icon(Icons.clear_rounded),
                        tooltip: '검색어 지우기',
                      ),
              ),
            ),
          ),
        ),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingLarge,
          ),
          child: Row(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.only(right: AppDimensions.spacingSmall),
                child: FilterChip(
                  selected: uiState.statusFilter == null,
                  label: Text('전체 (${uiState.allItems.length})'),
                  onSelected: (_) => notifier.setStatusFilter(null),
                ),
              ),
              for (final status in WordMasteryStatus.values)
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppDimensions.spacingSmall,
                  ),
                  child: FilterChip(
                    selected: uiState.statusFilter == status,
                    label: Text(
                      '${status.displayLabel} (${counts[status] ?? 0})',
                    ),
                    onSelected: (_) => notifier.setStatusFilter(
                      uiState.statusFilter == status ? null : status,
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        Expanded(
          child: filteredItems.isEmpty
              ? const EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: '조건에 맞는 북마크 단어가 없습니다',
                  subtitle: '다른 검색어를 입력하거나 이해도 필터를 변경해 보세요.',
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    const listPadding = EdgeInsets.fromLTRB(
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingExtraSmall,
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingLarge,
                    );
                    Widget buildWordCard(int index) {
                      final item = filteredItems[index];
                      return _BookmarkedWordCard(
                        item: item,
                        onTap: () => _openDetailSheet(
                          context: context,
                          ref: ref,
                          notifier: notifier,
                          item: item,
                        ),
                        onRemoveBookmark: () => notifier.setWordBookmarked(
                          wordId: item.word.id,
                          isBookmarked: false,
                        ),
                      );
                    }

                    if (constraints.maxWidth >= AdaptiveBreakpoints.medium) {
                      final scaledExtent =
                          24 + MediaQuery.textScalerOf(context).scale(66);
                      return GridView.builder(
                        padding: listPadding,
                        gridDelegate:
                            SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              mainAxisExtent: scaledExtent,
                              crossAxisSpacing: AppDimensions.spacingSmall,
                              mainAxisSpacing: AppDimensions.spacingSmall,
                            ),
                        itemCount: filteredItems.length,
                        itemBuilder: (context, index) => buildWordCard(index),
                      );
                    }
                    return ListView.separated(
                      padding: listPadding,
                      itemCount: filteredItems.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: AppDimensions.spacingSmall),
                      itemBuilder: (context, index) => buildWordCard(index),
                    );
                  },
                ),
        ),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppDimensions.spacingLarge,
              AppDimensions.spacingSmall,
              AppDimensions.spacingLarge,
              AppDimensions.spacingMedium,
            ),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => context.push(
                      AppRoutes.wordBookmarkStudyPath(VocabStudyMode.flashcard),
                    ),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(
                        AppDimensions.minTouchTargetSize,
                      ),
                    ),
                    icon: const Icon(Icons.style_outlined),
                    label: const Text('플래시카드'),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingSmall),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => context.push(
                      AppRoutes.wordBookmarkStudyPath(
                        VocabStudyMode.multipleChoice,
                      ),
                    ),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(
                        AppDimensions.minTouchTargetSize,
                      ),
                    ),
                    icon: const Icon(Icons.quiz_outlined),
                    label: const Text('4지선다 퀴즈'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
      ),
    );
  }

  void _openDetailSheet({
    required BuildContext context,
    required WidgetRef ref,
    required WordBookmarksViewModel notifier,
    required VocabListItem item,
  }) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AdaptiveBreakpoints.bottomSheetMaxWidth,
      ),
      builder: (sheetContext) => WordDetailSheet(
        initialItem: item,
        initialIsBookmarked: true,
        loadExampleSentence: notifier.loadExampleSentence,
        onUpdateMastery: (targetItem, rating) =>
            notifier.updateWordMastery(item: targetItem, rating: rating),
        onToggleBookmark: (nextValue) => notifier.setWordBookmarked(
          wordId: item.word.id,
          isBookmarked: nextValue,
        ),
        onSpeakText: (ref.read(ttsAvailabilityProvider).value ?? false)
            ? (text) => unawaited(ref.read(ttsServiceProvider).speak(text))
            : null,
        onStopSpeech: () => unawaited(ref.read(ttsServiceProvider).stop()),
      ),
    );
  }
}

final class _BookmarkedWordCard extends StatelessWidget {
  const _BookmarkedWordCard({
    required this.item,
    required this.onTap,
    required this.onRemoveBookmark,
  });

  final VocabListItem item;
  final VoidCallback onTap;
  final VoidCallback onRemoveBookmark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spacingLarge,
            AppDimensions.spacingMedium,
            AppDimensions.spacingSmall,
            AppDimensions.spacingMedium,
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Row(
                        children: <Widget>[
                          Flexible(
                            child: Text(
                              item.word.headword,
                              style: textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spacingSmall),
                          LevelBadge(level: item.word.level),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spacingExtraSmall),
                      Text(
                        item.primaryMeaningSummary,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.bodyMedium?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSmall),
              MasteryStatusBadge(status: item.masteryStatus),
              BookmarkToggleButton(
                isBookmarked: true,
                onPressed: onRemoveBookmark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
