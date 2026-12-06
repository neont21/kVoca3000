import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_view_model.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/mastery_status_badge.dart';
import 'package:k_voca_3000/ui/vocab_list/widgets/word_detail_sheet.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 선택한 어휘 수준([WordLevel])의 전체 단어를 사전순 목록·검색·상세 시트로 탐색하는 화면입니다.
final class VocabListScreen extends ConsumerStatefulWidget {
  /// 탐색할 어휘 수준 [level]로 [VocabListScreen]을 생성합니다.
  const VocabListScreen({super.key, required this.level});

  /// 표시할 어휘 권장 수준.
  final WordLevel level;

  @override
  ConsumerState<VocabListScreen> createState() => _VocabListScreenState();
}

final class _VocabListScreenState extends ConsumerState<VocabListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final listState = ref.watch(vocabListViewModelProvider(widget.level));
    final totalCount = listState.value?.allItems.length;
    final titleText = totalCount == null
        ? '${widget.level.displayLabel} 어휘'
        : '${widget.level.displayLabel} 어휘 ($totalCount)';

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: listState.when(
        loading: () => const LoadingStateView(message: '어휘 목록을 불러오는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '어휘 목록을 불러오는 중 오류가 발생했습니다.',
          onRetry: () =>
              ref.read(vocabListViewModelProvider(widget.level).notifier).refresh(),
        ),
        data: (uiState) => _VocabListBody(
          level: widget.level,
          uiState: uiState,
          searchController: _searchController,
        ),
      ),
    );
  }
}

final class _VocabListBody extends ConsumerWidget {
  const _VocabListBody({
    required this.level,
    required this.uiState,
    required this.searchController,
  });

  final WordLevel level;
  final VocabListUiState uiState;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(vocabListViewModelProvider(level).notifier);
    final bookmarkedIds =
        ref.watch(bookmarkedWordIdsStreamProvider).value ?? const <String>{};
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
            label: '단어 검색',
            child: TextField(
              controller: searchController,
              onChanged: notifier.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '영단어 또는 한국어 뜻 검색',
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
                  title: '조건에 맞는 단어가 없습니다',
                  subtitle: '다른 검색어를 입력하거나 이해도 필터를 변경해 보세요.',
                )
              : LayoutBuilder(
                  builder: (context, constraints) {
                    const listPadding = EdgeInsets.fromLTRB(
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingExtraSmall,
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingExtraLarge,
                    );
                    Widget buildWordCard(int index) {
                      final item = filteredItems[index];
                      final isBookmarked = bookmarkedIds.contains(item.word.id);
                      return _VocabWordCard(
                        item: item,
                        isBookmarked: isBookmarked,
                        onToggleBookmark: () => ref
                            .read(bookmarkRepositoryProvider)
                            .setBookmarked(
                              itemType: BookmarkItemType.word,
                              itemId: item.word.id,
                              isBookmarked: !isBookmarked,
                            ),
                        onTap: () => _openDetailSheet(
                          context: context,
                          ref: ref,
                          notifier: notifier,
                          item: item,
                          initialIsBookmarked: isBookmarked,
                        ),
                      );
                    }

                    if (constraints.maxWidth >= AdaptiveBreakpoints.medium) {
                      final scaledExtent =
                          24 + MediaQuery.textScalerOf(context).scale(64);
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
      ],
      ),
    );
  }

  void _openDetailSheet({
    required BuildContext context,
    required WidgetRef ref,
    required VocabListViewModel notifier,
    required VocabListItem item,
    required bool initialIsBookmarked,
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
        initialIsBookmarked: initialIsBookmarked,
        loadExampleSentence: notifier.loadExampleSentence,
        onUpdateMastery: (targetItem, rating) => notifier.updateWordMastery(
          item: targetItem,
          rating: rating,
        ),
        onToggleBookmark: (nextValue) => ref
            .read(bookmarkRepositoryProvider)
            .setBookmarked(
              itemType: BookmarkItemType.word,
              itemId: item.word.id,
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

final class _VocabWordCard extends StatelessWidget {
  const _VocabWordCard({
    required this.item,
    required this.isBookmarked,
    required this.onToggleBookmark,
    required this.onTap,
  });

  final VocabListItem item;
  final bool isBookmarked;
  final VoidCallback onToggleBookmark;
  final VoidCallback onTap;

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
                      Text(
                        item.word.headword,
                        style: textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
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
                isBookmarked: isBookmarked,
                onPressed: onToggleBookmark,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
