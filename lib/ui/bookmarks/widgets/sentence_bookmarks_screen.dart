import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/sentence_bookmark_study_screen.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 북마크한 구문 문장 목록을 조회·검색하고, 선택한 문장 또는 전체 목록으로
/// 끊어 읽기 집중 복습 퀴즈를 시작하는 화면입니다.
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

  void _openStudyScreen({
    required BuildContext context,
    required List<GrammarSentence> sentences,
    required bool isSingleSentence,
  }) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (routeContext) => SentenceBookmarkStudyScreen(
          sentences: sentences,
          isSingleSentence: isSingleSentence,
        ),
      ),
    );
  }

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
                vertical: AppDimensions.spacingExtraSmall,
              ),
              child: Row(
                children: <Widget>[
                  FilterChip(
                    label: Text('전체 (${uiState.allSentences.length})'),
                    selected: uiState.categoryFilter == null,
                    onSelected: (_) => notifier.setCategoryFilter(null),
                  ),
                  for (final entry in categoryCounts.entries) ...<Widget>[
                    const SizedBox(width: AppDimensions.spacingSmall),
                    FilterChip(
                      label: Text('${entry.key.displayLabel} (${entry.value})'),
                      selected: uiState.categoryFilter == entry.key,
                      onSelected: (_) => notifier.setCategoryFilter(entry.key),
                    ),
                  ],
                ],
              ),
            ),
          Expanded(
            child: filteredSentences.isEmpty
                ? const EmptyStateView(
                    icon: Icons.search_off_rounded,
                    title: '조건에 맞는 구문이 없습니다',
                    subtitle: '검색어나 문법 필터를 변경해 보세요.',
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingSmall,
                      AppDimensions.spacingLarge,
                      AppDimensions.spacingLarge,
                    ),
                    itemCount: filteredSentences.length,
                    separatorBuilder: (context, index) =>
                        const SizedBox(height: AppDimensions.spacingSmall),
                    itemBuilder: (context, index) {
                      final sentence = filteredSentences[index];
                      return _BookmarkedSentenceCard(
                        sentence: sentence,
                        onTap: () => _openStudyScreen(
                          context: context,
                          sentences: <GrammarSentence>[sentence],
                          isSingleSentence: true,
                        ),
                        onRemoveBookmark: () => unawaited(
                          notifier.setSentenceBookmarked(
                            sentenceId: sentence.id,
                            isBookmarked: false,
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (filteredSentences.isNotEmpty)
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spacingLarge,
                  AppDimensions.spacingSmall,
                  AppDimensions.spacingLarge,
                  AppDimensions.spacingMedium,
                ),
                child: FilledButton.icon(
                  onPressed: () => _openStudyScreen(
                    context: context,
                    sentences: filteredSentences,
                    isSingleSentence: false,
                  ),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppDimensions.minTouchTargetSize,
                    ),
                  ),
                  icon: const Icon(Icons.edit_note_rounded),
                  label: Text('끊어 읽기 집중 복습 (${filteredSentences.length})'),
                ),
              ),
            ),
        ],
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
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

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
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      '${sentence.grammarCategory.displayLabel} · ${sentence.curriculumFormName}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spacingExtraSmall),
                    Text(
                      sentence.englishText,
                      style: textTheme.titleSmall,
                    ),
                    const SizedBox(height: AppDimensions.spacingExtraSmall),
                    Text(
                      '탭하여 끊어 읽기 복습',
                      style: textTheme.labelSmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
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
