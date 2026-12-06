import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_view_model.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunk_highlight_quiz_card.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/grammar_category_filter_bar.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// Track 2 단어 연계 구문·문법 끊어 읽기 하이라이트 퀴즈 화면입니다.
final class GrammarTrackScreen extends ConsumerWidget {
  /// [GrammarTrackScreen] 인스턴스를 생성합니다.
  const GrammarTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackState = ref.watch(grammarTrackViewModelProvider);
    final bookmarkedSentenceIds =
        ref.watch(bookmarkedSentenceIdsStreamProvider).value ??
        const <String>{};

    return Scaffold(
      appBar: AppBar(
        title: const Text('구문·문법'),
        actions: <Widget>[
          CompactAppBarActionButton(
            icon: bookmarkedSentenceIds.isNotEmpty
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            tooltip: '북마크 구문장',
            isHighlighted: bookmarkedSentenceIds.isNotEmpty,
            onPressed: () => context.push(AppRoutes.sentenceBookmarks),
          ),
        ],
      ),
      body: trackState.when(
        loading: () => const LoadingStateView(message: '연계 구문 문장을 불러오는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '구문 학습 데이터를 불러오는 중 오류가 발생했습니다.',
          onRetry: () =>
              ref.read(grammarTrackViewModelProvider.notifier).refresh(),
        ),
        data: (session) => _GrammarTrackBody(session: session),
      ),
    );
  }
}

final class _GrammarTrackBody extends ConsumerWidget {
  const _GrammarTrackBody({required this.session});

  final GrammarTrackUiState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(grammarTrackViewModelProvider.notifier);
    final currentItem = session.currentItem;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return AdaptiveContentContainer(
      child: Padding(
        padding: AppDimensions.screenPadding,
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GrammarCategoryFilterBar(
            selectedCategories: session.selectedCategories,
            categoryProgress: session.categoryProgress,
            onApply: notifier.applyCategories,
            onSelectAll: notifier.selectAllCategories,
          ),
          const SizedBox(height: AppDimensions.spacingSmall),
          Align(
            alignment: Alignment.centerLeft,
            child: FilterChip(
              selected: session.onlyWrongSentences,
              label: Text(
                session.wrongSentenceCount > 0
                    ? '오답 복습 (${session.wrongSentenceCount})'
                    : '오답 복습',
              ),
              onSelected: (_) => notifier.toggleWrongOnlyFilter(),
            ),
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          if (currentItem == null)
            Expanded(
              child: EmptyStateView(
                icon: Icons.menu_book_outlined,
                title: session.onlyWrongSentences
                    ? '오답 복습할 구문이 없습니다'
                    : '표시할 구문 예문이 없습니다',
                subtitle: session.onlyWrongSentences
                    ? '선택한 문법 범위에서 틀린 기록이 있는 구문이 아직 없습니다.'
                    : '다른 문법 카테고리를 선택하거나 어휘 번들 상태를 확인해 주세요.',
                action: session.onlyWrongSentences
                    ? FilledButton.icon(
                        onPressed: notifier.toggleWrongOnlyFilter,
                        icon: const Icon(Icons.arrow_back_rounded),
                        label: const Text('전체 구문으로 돌아가기'),
                      )
                    : null,
              ),
            )
          else
            Expanded(
              child: ListView(
                children: <Widget>[
                  Padding(
                    padding: const EdgeInsets.only(
                      bottom: AppDimensions.spacingSmall,
                    ),
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: Wrap(
                            crossAxisAlignment: WrapCrossAlignment.center,
                            spacing: AppDimensions.spacingSmall,
                            runSpacing: AppDimensions.spacingExtraSmall,
                            children: <Widget>[
                              Text(
                                currentItem
                                    .sentence
                                    .grammarCategory
                                    .displayLabel,
                                style: textTheme.labelLarge?.copyWith(
                                  color: colorScheme.primary,
                                ),
                              ),
                              if (currentItem.matchedWeakWordIds.isNotEmpty)
                                Text(
                                  '오답 연계 ${currentItem.matchedWeakWordIds.length}단어',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colorScheme.error,
                                  ),
                                ),
                              Text(
                                '완료 ${session.masteredCount}/${session.totalSentenceCount}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Builder(
                          builder: (bookmarkContext) {
                            final bookmarkedIds =
                                ref
                                    .watch(bookmarkedSentenceIdsStreamProvider)
                                    .value ??
                                const <String>{};
                            final isBookmarked = bookmarkedIds.contains(
                              currentItem.sentence.id,
                            );
                            return BookmarkToggleButton(
                              isBookmarked: isBookmarked,
                              onPressed: () => ref
                                  .read(bookmarkRepositoryProvider)
                                  .setBookmarked(
                                    itemType: BookmarkItemType.sentence,
                                    itemId: currentItem.sentence.id,
                                    isBookmarked: !isBookmarked,
                                  ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  ChunkHighlightQuizCard(
                    sentence: currentItem.sentence,
                    wordTokens: session.quizWordTokens,
                    activeBrush: session.activeBrush,
                    assignedBuckets: session.assignedBuckets,
                    feedback: session.quizFeedback,
                    mistakeExplanations: session.mistakeExplanations,
                    canSubmit: session.canSubmitQuiz,
                    onSelectBrush: notifier.selectBrush,
                    onToggleWord: notifier.toggleWordAssignment,
                    onReset: notifier.resetQuizAssignments,
                    onSubmit: notifier.submitChunkingQuiz,
                    onSpeakText:
                        (ref.watch(ttsAvailabilityProvider).value ?? false)
                        ? (text) =>
                              unawaited(ref.read(ttsServiceProvider).speak(text))
                        : null,
                  ),
                  const SizedBox(height: AppDimensions.spacingMedium),
                  OutlinedButton.icon(
                    onPressed: notifier.moveToNextSentence,
                    icon: const Icon(Icons.arrow_forward_rounded),
                    label: Text(
                      '다음 구문 (${session.currentIndex + 1} / ${session.recommendations.length})',
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      ),
    );
  }
}
