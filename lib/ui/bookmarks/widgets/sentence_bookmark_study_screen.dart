import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/tts_service.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmark_study_view_model.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunk_highlight_quiz_card.dart';
import 'package:material_ui/material_ui.dart';

/// 북마크 구문 목록에서 선택한 단일 문장 또는 전체 목록을 끊어 읽기 퀴즈로 복습하는 화면입니다.
final class SentenceBookmarkStudyScreen extends ConsumerStatefulWidget {
  /// [SentenceBookmarkStudyScreen] 인스턴스를 생성합니다.
  const SentenceBookmarkStudyScreen({
    super.key,
    required this.sentences,
    this.initialIndex = 0,
    this.isSingleSentence = false,
  });

  /// 복습 대상 구문 목록.
  final List<GrammarSentence> sentences;

  /// 첫 번째로 풀이를 시작할 구문 인덱스.
  final int initialIndex;

  /// 개별 문장 카드에서 진입한 단일 문장 복습 모드 여부.
  ///
  /// `true`이면 진행률 바와 하단 `다음 구문`/`복습 마치기` 버튼을 숨겨
  /// 상단 뒤로가기 버튼과 중복되지 않게 깔끔하게 표시합니다.
  final bool isSingleSentence;

  @override
  ConsumerState<SentenceBookmarkStudyScreen> createState() =>
      _SentenceBookmarkStudyScreenState();
}

final class _SentenceBookmarkStudyScreenState
    extends ConsumerState<SentenceBookmarkStudyScreen> {
  late final TtsService _ttsService;

  @override
  void initState() {
    super.initState();
    _ttsService = ref.read(ttsServiceProvider);
    Future<void>.microtask(() {
      if (!mounted) {
        return;
      }
      ref
          .read(sentenceBookmarkStudyViewModelProvider.notifier)
          .startSession(
            sentences: widget.sentences,
            initialIndex: widget.initialIndex,
          );
    });
  }

  @override
  void dispose() {
    unawaited(_ttsService.stop());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sentenceBookmarkStudyViewModelProvider);
    final notifier = ref.read(sentenceBookmarkStudyViewModelProvider.notifier);
    final totalCount = session.queue.length;
    final titleText = widget.isSingleSentence
        ? '구문 끊어 읽기'
        : (totalCount == 0 ? '북마크 구문 복습' : '북마크 구문 복습 ($totalCount)');

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: session.isSessionComplete
          ? _CompletedReviewView(
              completedCount: session.completedCount,
              remainingBookmarkCount: session.queue.length,
              onRestart: notifier.restartSession,
            )
          : _ActiveQuizBody(
              session: session,
              isSingleSentence: widget.isSingleSentence,
            ),
    );
  }
}

final class _ActiveQuizBody extends ConsumerWidget {
  const _ActiveQuizBody({
    required this.session,
    required this.isSingleSentence,
  });

  final SentenceBookmarkStudyUiState session;
  final bool isSingleSentence;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(sentenceBookmarkStudyViewModelProvider.notifier);
    final currentSentence = session.currentSentence!;
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final isTtsAvailable = ref.watch(ttsAvailabilityProvider).value ?? false;
    final isLastSentence = session.currentIndex + 1 >= session.queue.length;

    return SafeArea(
      top: false,
      child: AdaptiveContentContainer(
        child: SingleChildScrollView(
          padding: AppDimensions.screenPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              if (!isSingleSentence) ...<Widget>[
                LinearProgressIndicator(
                  value: session.queue.isEmpty
                      ? 0
                      : session.currentIndex / session.queue.length,
                  semanticsLabel:
                      '복습 진행률 (${session.currentIndex + 1} / ${session.queue.length})',
                ),
                const SizedBox(height: AppDimensions.spacingMedium),
              ],
              Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          currentSentence.grammarCategory.displayLabel,
                          style: textTheme.labelMedium?.copyWith(
                            color: colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: AppDimensions.spacingExtraSmall),
                        Text(
                          currentSentence.curriculumFormName,
                          style: textTheme.bodySmall?.copyWith(
                            color: colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  BookmarkToggleButton(
                    isBookmarked: true,
                    onPressed: () async {
                      await notifier.removeCurrentBookmark();
                      if (isSingleSentence && context.mounted) {
                        await Navigator.of(context).maybePop();
                      }
                    },
                  ),
                ],
              ),
              const SizedBox(height: AppDimensions.spacingSmall),
              ChunkHighlightQuizCard(
                sentence: currentSentence,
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
                onSpeakText: isTtsAvailable
                    ? (text) =>
                          unawaited(ref.read(ttsServiceProvider).speak(text))
                    : null,
              ),
              if (!isSingleSentence) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingMedium),
                OutlinedButton.icon(
                  onPressed: notifier.moveToNextSentence,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppDimensions.minTouchTargetSize,
                    ),
                  ),
                  icon: Icon(
                    isLastSentence
                        ? Icons.check_circle_outline_rounded
                        : Icons.arrow_forward_rounded,
                  ),
                  label: Text(
                    isLastSentence
                        ? '복습 마치기 (${session.currentIndex + 1} / ${session.queue.length})'
                        : '다음 구문 (${session.currentIndex + 1} / ${session.queue.length})',
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

final class _CompletedReviewView extends StatelessWidget {
  const _CompletedReviewView({
    required this.completedCount,
    required this.remainingBookmarkCount,
    required this.onRestart,
  });

  final int completedCount;
  final int remainingBookmarkCount;
  final VoidCallback onRestart;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Center(
      child: AdaptiveContentContainer(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spacingDoubleExtraLarge),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                Icons.celebration_rounded,
                size: 56,
                color: colorScheme.primary,
              ),
              const SizedBox(height: AppDimensions.spacingLarge),
              Text(
                '북마크 구문 복습을 마쳤습니다',
                style: textTheme.titleLarge,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(
                remainingBookmarkCount == 0
                    ? '총 $completedCount개 구문을 정리하고 북마크를 모두 비웠습니다.'
                    : '총 $completedCount개 구문을 복습했습니다. 남은 북마크 $remainingBookmarkCount개를 다시 풀어볼 수 있습니다.',
                style: textTheme.bodyMedium?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spacingExtraLarge),
              if (remainingBookmarkCount > 0) ...<Widget>[
                FilledButton.icon(
                  onPressed: onRestart,
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(
                      AppDimensions.minTouchTargetSize,
                    ),
                  ),
                  icon: const Icon(Icons.refresh_rounded),
                  label: const Text('다시 복습하기'),
                ),
                const SizedBox(height: AppDimensions.spacingSmall),
              ],
              OutlinedButton(
                onPressed: () => Navigator.of(context).maybePop(),
                style: OutlinedButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppDimensions.minTouchTargetSize,
                  ),
                ),
                child: const Text('목록으로 돌아가기'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
