import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_view_model.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunked_sentence_view.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/grammar_category_filter_bar.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/word_order_quiz_card.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// Track 2 단어 연계 구문·문법 학습, 끊어 읽기 토글 및 어순 배열 퀴즈 화면입니다.
final class GrammarTrackScreen extends ConsumerWidget {
  /// [GrammarTrackScreen] 인스턴스를 생성합니다.
  const GrammarTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackState = ref.watch(grammarTrackViewModelProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('구문·문법')),
      body: trackState.when(
        loading: () => const LoadingStateView(message: '연계 구문을 추천하는 중입니다.'),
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
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final currentItem = session.currentItem;

    return Padding(
      padding: AppDimensions.screenPadding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          GrammarCategoryFilterBar(
            selectedCategories: session.selectedCategories,
            onApply: notifier.applyCategories,
            onSelectAll: notifier.selectAllCategories,
          ),
          const SizedBox(height: AppDimensions.spacingMedium),
          if (currentItem == null)
            const Expanded(
              child: EmptyStateView(
                icon: Icons.menu_book_outlined,
                title: '표시할 구문 예문이 없습니다',
                subtitle: '필터를 변경하거나 학습 번들 데이터를 확인해 주세요.',
              ),
            )
          else
            Expanded(
              child: ListView(
                children: <Widget>[
                  Card(
                    child: Padding(
                      padding: AppDimensions.studyCardPadding,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: <Widget>[
                              Expanded(
                                child: Text(
                                  currentItem
                                      .sentence
                                      .grammarCategory
                                      .displayLabel,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colorScheme.primary,
                                  ),
                                ),
                              ),
                              Row(
                                mainAxisSize: MainAxisSize.min,
                                children: <Widget>[
                                  Text('끊어 읽기', style: textTheme.labelMedium),
                                  const SizedBox(
                                    width: AppDimensions.spacingExtraSmall,
                                  ),
                                  Switch(
                                    value: session.showChunking,
                                    onChanged: (_) => notifier.toggleChunking(),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          if (currentItem
                              .matchedWeakWordIds
                              .isNotEmpty) ...<Widget>[
                            const SizedBox(height: AppDimensions.spacingSmall),
                            Text(
                              'Track 1 오답 연계 단어 ${currentItem.matchedWeakWordIds.length}개 포함',
                              style: textTheme.labelSmall?.copyWith(
                                color: colorScheme.error,
                              ),
                            ),
                          ],
                          const SizedBox(height: AppDimensions.spacingMedium),
                          ChunkedSentenceView(
                            sentence: currentItem.sentence,
                            showChunking: session.showChunking,
                          ),
                          const SizedBox(height: AppDimensions.spacingLarge),
                          const Divider(),
                          const SizedBox(height: AppDimensions.spacingSmall),
                          Text(
                            currentItem.sentence.koreanTranslation,
                            style: textTheme.bodyLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingLarge),
                  WordOrderQuizCard(
                    shuffledTokens: session.shuffledTokens,
                    selectedTokenIndices: session.selectedTokenIndices,
                    feedback: session.quizFeedback,
                    canSubmit: session.canSubmitQuiz,
                    onToggleToken: notifier.toggleQuizToken,
                    onReset: notifier.resetQuizSelection,
                    onSubmit: notifier.submitQuiz,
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
    );
  }
}
