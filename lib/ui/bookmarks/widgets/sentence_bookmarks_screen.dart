import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunked_sentence_view.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 북마크한 구문 문장을 모아보고 검색·끊어 읽기 구조 분석으로 다시 살펴보는 화면입니다.
final class SentenceBookmarksScreen extends ConsumerStatefulWidget {
  /// [SentenceBookmarksScreen] 인스턴스를 생성합니다.
  const SentenceBookmarksScreen({super.key});

  @override
  ConsumerState<SentenceBookmarksScreen> createState() =>
      _SentenceBookmarksScreenState();
}

final class _SentenceBookmarksScreenState
    extends ConsumerState<SentenceBookmarksScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bookmarksState = ref.watch(sentenceBookmarksViewModelProvider);
    final totalCount = bookmarksState.value?.allSentences.length;
    final titleText = totalCount == null
        ? '북마크 구문장'
        : '북마크 구문장 ($totalCount)';

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: bookmarksState.when(
        loading: () => const LoadingStateView(message: '북마크 구문장을 불러오는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '북마크 구문장을 불러오는 중 오류가 발생했습니다.',
          onRetry: () => ref.invalidate(sentenceBookmarksViewModelProvider),
        ),
        data: (uiState) => _SentenceBookmarksBody(
          uiState: uiState,
          searchController: _searchController,
        ),
      ),
    );
  }
}

final class _SentenceBookmarksBody extends ConsumerWidget {
  const _SentenceBookmarksBody({
    required this.uiState,
    required this.searchController,
  });

  final SentenceBookmarksUiState uiState;
  final TextEditingController searchController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (uiState.allSentences.isEmpty) {
      return const EmptyStateView(
        icon: Icons.bookmark_border_rounded,
        title: '저장된 구문이 없습니다',
        subtitle: '구문·문법 학습에서 헷갈리는 문장을\n북마크해 보세요.',
      );
    }

    final notifier = ref.read(sentenceBookmarksViewModelProvider.notifier);
    final filteredSentences = uiState.filteredSentences;
    final categoryCounts = uiState.categoryCounts;

    return AdaptiveContentContainer(
      maxWidth: AdaptiveBreakpoints.sentenceListMaxWidth,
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
            label: '북마크 구문 검색',
            child: TextField(
              controller: searchController,
              onChanged: notifier.setSearchQuery,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '영어 구문, 해석 또는 문법 항목 검색',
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
        if (categoryCounts.length > 1)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingLarge,
            ),
            child: Row(
              children: <Widget>[
                Padding(
                  padding: const EdgeInsets.only(
                    right: AppDimensions.spacingSmall,
                  ),
                  child: FilterChip(
                    selected: uiState.categoryFilter == null,
                    label: Text('전체 (${uiState.allSentences.length})'),
                    onSelected: (_) => notifier.setCategoryFilter(null),
                  ),
                ),
                for (final entry in categoryCounts.entries)
                  Padding(
                    padding: const EdgeInsets.only(
                      right: AppDimensions.spacingSmall,
                    ),
                    child: FilterChip(
                      selected: uiState.categoryFilter == entry.key,
                      label: Text('${entry.key.displayLabel} (${entry.value})'),
                      onSelected: (_) => notifier.setCategoryFilter(
                        uiState.categoryFilter == entry.key ? null : entry.key,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        const SizedBox(height: AppDimensions.spacingSmall),
        Expanded(
          child: filteredSentences.isEmpty
              ? const EmptyStateView(
                  icon: Icons.search_off_rounded,
                  title: '조건에 맞는 북마크 구문이 없습니다',
                  subtitle: '다른 검색어를 입력하거나 문법 카테고리를 변경해 보세요.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.fromLTRB(
                    AppDimensions.spacingLarge,
                    AppDimensions.spacingExtraSmall,
                    AppDimensions.spacingLarge,
                    AppDimensions.spacingExtraLarge,
                  ),
                  itemCount: filteredSentences.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimensions.spacingSmall),
                  itemBuilder: (context, index) {
                    final sentence = filteredSentences[index];
                    return _BookmarkedSentenceCard(
                      sentence: sentence,
                      onTap: () => _openSentenceDetailSheet(
                        context: context,
                        notifier: notifier,
                        sentence: sentence,
                      ),
                      onRemoveBookmark: () => notifier.setSentenceBookmarked(
                        sentenceId: sentence.id,
                        isBookmarked: false,
                      ),
                    );
                  },
                ),
        ),
      ],
      ),
    );
  }

  void _openSentenceDetailSheet({
    required BuildContext context,
    required SentenceBookmarksViewModel notifier,
    required GrammarSentence sentence,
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
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusExtraLarge),
        ),
      ),
      builder: (sheetContext) => _SentenceBookmarkDetailSheet(
        sentence: sentence,
        onToggleBookmark: (nextValue) => notifier.setSentenceBookmarked(
          sentenceId: sentence.id,
          isBookmarked: nextValue,
        ),
      ),
    );
  }
}

final class _BookmarkedSentenceCard extends StatelessWidget {
  const _BookmarkedSentenceCard({
    required this.sentence,
    required this.onTap,
    required this.onRemoveBookmark,
  });

  final GrammarSentence sentence;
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
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Expanded(
                child: MergeSemantics(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        '${sentence.grammarCategory.displayLabel} · ${sentence.curriculumFormName}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.primary,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: AppDimensions.spacingExtraSmall),
                      Text(
                        sentence.englishText,
                        style: textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spacingExtraSmall),
                      Text(
                        sentence.koreanTranslation,
                        style: textTheme.bodySmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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

/// 북마크한 구문의 끊어 읽기 색상 분석과 해석을 다시 살펴보는 상세 바텀시트입니다.
final class _SentenceBookmarkDetailSheet extends StatefulWidget {
  const _SentenceBookmarkDetailSheet({
    required this.sentence,
    required this.onToggleBookmark,
  });

  final GrammarSentence sentence;
  final Future<void> Function(bool nextValue) onToggleBookmark;

  @override
  State<_SentenceBookmarkDetailSheet> createState() =>
      _SentenceBookmarkDetailSheetState();
}

final class _SentenceBookmarkDetailSheetState
    extends State<_SentenceBookmarkDetailSheet> {
  bool _showChunking = true;
  bool _isBookmarked = true;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final sentence = widget.sentence;

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraSmall,
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    sentence.grammarCategory.displayLabel,
                    style: textTheme.labelLarge?.copyWith(
                      color: colorScheme.primary,
                    ),
                  ),
                ),
                BookmarkToggleButton(
                  isBookmarked: _isBookmarked,
                  onPressed: () async {
                    final nextValue = !_isBookmarked;
                    setState(() {
                      _isBookmarked = nextValue;
                    });
                    await widget.onToggleBookmark(nextValue);
                  },
                ),
              ],
            ),
            Text(
              sentence.curriculumFormName,
              style: textTheme.bodySmall?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Container(
              padding: AppDimensions.cardPadding,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerLow,
                borderRadius: AppDimensions.borderRadiusLarge,
              ),
              child: ChunkedSentenceView(
                sentence: sentence,
                showChunking: _showChunking,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Semantics(
              header: true,
              child: Text('한국어 해석', style: textTheme.labelMedium),
            ),
            const SizedBox(height: AppDimensions.spacingExtraSmall),
            Text(sentence.koreanTranslation, style: textTheme.bodyLarge),
            const SizedBox(height: AppDimensions.spacingMedium),
            SwitchListTile.adaptive(
              contentPadding: EdgeInsets.zero,
              value: _showChunking,
              onChanged: (value) {
                setState(() {
                  _showChunking = value;
                });
              },
              title: const Text('끊어 읽기 구조 표시'),
            ),
          ],
        ),
      ),
    );
  }
}
