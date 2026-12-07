import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/bookmark_study_view_model.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/core/ui/vocab_study_keyboard_handler.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/fsrs_rating_bar.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_flashcard.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_quiz_card.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// 북마크된 단어만 대상으로 플래시카드 또는 4지선다 퀴즈 집중 복습을 수행하는 화면입니다.
final class BookmarkStudyScreen extends ConsumerWidget {
  /// 복습 모드([studyMode])로 [BookmarkStudyScreen]을 생성합니다.
  const BookmarkStudyScreen({super.key, required this.studyMode});

  /// 실행할 복습 모드 (`flashcard` 또는 `multipleChoice`).
  final VocabStudyMode studyMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final studyState = ref.watch(bookmarkStudyViewModelProvider(studyMode));
    final titleText = switch (studyMode) {
      VocabStudyMode.flashcard => '북마크 플래시카드',
      VocabStudyMode.multipleChoice => '북마크 4지선다 퀴즈',
    };

    return Scaffold(
      appBar: AppBar(title: Text(titleText)),
      body: studyState.when(
        loading: () => const LoadingStateView(message: '북마크 학습 세션을 준비 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '북마크 학습 세션을 불러오는 중 오류가 발생했습니다.',
          onRetry: () => ref
              .read(bookmarkStudyViewModelProvider(studyMode).notifier)
              .restartSession(),
        ),
        data: (session) =>
            _BookmarkStudyBody(studyMode: studyMode, session: session),
      ),
    );
  }
}

final class _BookmarkStudyBody extends ConsumerWidget {
  const _BookmarkStudyBody({required this.studyMode, required this.session});

  final VocabStudyMode studyMode;
  final BookmarkStudyUiState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(
      bookmarkStudyViewModelProvider(studyMode).notifier,
    );
    final bookmarkedIds =
        ref.watch(bookmarkedWordIdsStreamProvider).value ?? const <String>{};
    final currentCard = session.currentCard;

    if (currentCard == null) {
      final hasCompleted = session.completedCount > 0;
      return EmptyStateView(
        icon: hasCompleted
            ? Icons.check_circle_outline_rounded
            : Icons.bookmark_border_rounded,
        title: hasCompleted ? '북마크 학습을 완료했습니다!' : '학습할 북마크 단어가 없습니다',
        subtitle: hasCompleted
            ? '북마크한 단어 ${session.completedCount}개를 모두 학습했습니다.'
            : '단어 학습에서 헷갈리는 단어를 먼저 북마크해 보세요.',
        action: hasCompleted
            ? FilledButton.icon(
                onPressed: notifier.restartSession,
                icon: const Icon(Icons.refresh_rounded),
                label: const Text('다시 학습하기'),
              )
            : null,
      );
    }

    final isBookmarked = bookmarkedIds.contains(currentCard.word.id);
    Future<void> toggleBookmark() => ref
        .read(bookmarkRepositoryProvider)
        .setBookmarked(
          itemType: BookmarkItemType.word,
          itemId: currentCard.word.id,
          isBookmarked: !isBookmarked,
        );

    final showKeyboardHints = ref.watch(keyboardModeProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return VocabStudyKeyboardHandler(
      enabled: true,
      studyMode: studyMode,
      isRevealed: session.isRevealed,
      hasAnsweredQuiz: session.hasAnsweredQuiz,
      isSelectedOptionCorrect: session.isSelectedOptionCorrect,
      quizOptionCount: session.quizOptions.length,
      onSelectQuizOption: notifier.selectQuizOption,
      onRateQuizConfidence: notifier.confirmCorrectQuizConfidence,
      onNextAfterWrongQuiz: notifier.moveToNextCardAfterQuiz,
      onRevealFlashcard: notifier.revealAnswer,
      onRateFlashcard: notifier.submitRating,
      child: SafeArea(
        top: false,
        child: AdaptiveContentContainer(
          child: Padding(
            padding: AppDimensions.screenPadding,
            child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            LinearProgressIndicator(
              value: session.queue.isEmpty
                  ? 0
                  : session.currentIndex / session.queue.length,
              semanticsLabel:
                  '학습 진행률 (${session.currentIndex + 1} / ${session.queue.length})',
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Expanded(
              child: SingleChildScrollView(
                child: Builder(
                  builder: (cardContext) {
                    final isTtsAvailable =
                        ref.watch(ttsAvailabilityProvider).value ?? false;
                    final ValueChanged<String>? onSpeakText = isTtsAvailable
                        ? (text) =>
                              unawaited(ref.read(ttsServiceProvider).speak(text))
                        : null;
                    return switch (studyMode) {
                      VocabStudyMode.flashcard => VocabFlashcard(
                        card: currentCard,
                        isRevealed: session.isRevealed,
                        onReveal: notifier.revealAnswer,
                        isBookmarked: isBookmarked,
                        onToggleBookmark: toggleBookmark,
                        onSpeakText: onSpeakText,
                      ),
                      VocabStudyMode.multipleChoice => VocabQuizCard(
                        card: currentCard,
                        options: session.quizOptions,
                        selectedOptionIndex: session.selectedOptionIndex,
                        onSelectOption: notifier.selectQuizOption,
                        isBookmarked: isBookmarked,
                        onToggleBookmark: toggleBookmark,
                        onSpeakText: onSpeakText,
                      ),
                    };
                  },
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            switch (studyMode) {
              VocabStudyMode.flashcard =>
                session.isRevealed
                    ? FsrsRatingBar(
                        intervalPreviews: session.intervalPreviews,
                        shortcutHints: showKeyboardHints
                            ? const <ReviewRating, String>{
                                ReviewRating.again: 'Q',
                                ReviewRating.hard: 'W',
                                ReviewRating.good: 'E',
                                ReviewRating.easy: 'R',
                              }
                            : const <ReviewRating, String>{},
                        onRate: notifier.submitRating,
                      )
                    : FilledButton(
                        onPressed: notifier.revealAnswer,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Text('뜻과 예문 보기'),
                            if (showKeyboardHints) ...<Widget>[
                              const SizedBox(width: AppDimensions.spacingSmall),
                              KeycapHintBadge(
                                label: 'Space',
                                foregroundColor: colorScheme.onPrimary,
                              ),
                            ],
                          ],
                        ),
                      ),
              VocabStudyMode.multipleChoice =>
                !session.hasAnsweredQuiz
                    ? const SizedBox.shrink()
                    : session.isSelectedOptionCorrect
                    ? FsrsRatingBar(
                        intervalPreviews: session.intervalPreviews,
                        showInterval: false,
                        ratings: const <ReviewRating>[
                          ReviewRating.hard,
                          ReviewRating.good,
                          ReviewRating.easy,
                        ],
                        customLabels: const <ReviewRating, String>{
                          ReviewRating.hard: '긴가민가',
                          ReviewRating.good: '보통',
                          ReviewRating.easy: '확실함',
                        },
                        shortcutHints: showKeyboardHints
                            ? const <ReviewRating, String>{
                                ReviewRating.hard: 'Q',
                                ReviewRating.good: 'W',
                                ReviewRating.easy: 'E',
                              }
                            : const <ReviewRating, String>{},
                        onRate: notifier.confirmCorrectQuizConfidence,
                      )
                    : FilledButton.icon(
                        onPressed: notifier.moveToNextCardAfterQuiz,
                        icon: const Icon(Icons.arrow_forward_rounded),
                        label: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            const Text('다음 단어'),
                            if (showKeyboardHints) ...<Widget>[
                              const SizedBox(width: AppDimensions.spacingSmall),
                              KeycapHintBadge(
                                label: 'Enter',
                                foregroundColor: colorScheme.onPrimary,
                              ),
                            ],
                          ],
                        ),
                      ),
            },
          ],
        ),
        ),
      ),
      ),
    );
  }
}
