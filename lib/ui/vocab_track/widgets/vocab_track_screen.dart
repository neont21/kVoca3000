import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/routing/routes.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/core/ui/state_views.dart';
import 'package:k_voca_3000/ui/core/ui/vocab_study_keyboard_handler.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/fsrs_rating_bar.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/level_filter_bar.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_flashcard.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_quiz_card.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:material_ui/material_ui.dart';

/// Track 1 수준별 단어 학습(플래시카드 / 4지선다 퀴즈) 및 FSRS-5 복습 세션을 제공하는 화면입니다.
final class VocabTrackScreen extends ConsumerWidget {
  /// [VocabTrackScreen] 인스턴스를 생성합니다.
  const VocabTrackScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trackState = ref.watch(vocabTrackViewModelProvider);
    final bookmarkedWordIds =
        ref.watch(bookmarkedWordIdsStreamProvider).value ?? const <String>{};

    return Scaffold(
      appBar: AppBar(
        title: const Text('단어 학습'),
        actions: <Widget>[
          CompactAppBarActionButton(
            icon: bookmarkedWordIds.isNotEmpty
                ? Icons.bookmark_rounded
                : Icons.bookmark_border_rounded,
            tooltip: '북마크 단어장',
            isHighlighted: bookmarkedWordIds.isNotEmpty,
            onPressed: () => context.push(AppRoutes.wordBookmarks),
          ),
        ],
      ),
      body: trackState.when(
        loading: () => const LoadingStateView(message: '단어 학습 세션을 준비하는 중입니다.'),
        error: (error, stackTrace) => ErrorStateView(
          message: error is AppException
              ? error.userMessage
              : '단어 학습 세션을 불러오는 중 오류가 발생했습니다.',
          onRetry: () =>
              ref.read(vocabTrackViewModelProvider.notifier).reloadSession(),
        ),
        data: (session) => _VocabTrackBody(session: session),
      ),
    );
  }
}

final class _VocabTrackBody extends ConsumerWidget {
  const _VocabTrackBody({required this.session});

  final VocabTrackUiState session;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notifier = ref.read(vocabTrackViewModelProvider.notifier);
    final currentCard = session.currentCard;
    final showKeyboardHints = ref.watch(keyboardModeProvider);
    final colorScheme = Theme.of(context).colorScheme;

    return VocabStudyKeyboardHandler(
      enabled: currentCard != null,
      studyMode: session.studyMode,
      isRevealed: session.isRevealed,
      hasAnsweredQuiz: session.hasAnsweredQuiz,
      isSelectedOptionCorrect: session.isSelectedOptionCorrect,
      quizOptionCount: session.quizOptions.length,
      onSelectQuizOption: notifier.selectQuizOption,
      onRateQuizConfidence: notifier.confirmCorrectQuizConfidence,
      onNextAfterWrongQuiz: notifier.moveToNextCardAfterQuiz,
      onRevealFlashcard: notifier.revealAnswer,
      onRateFlashcard: notifier.submitRating,
      child: AdaptiveContentContainer(
        child: Padding(
          padding: AppDimensions.screenPadding,
          child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          LevelFilterBar(
            selectedLevels: session.selectedLevels,
            onToggle: notifier.toggleLevelFilter,
            isLevelFilterLocked: session.isSessionInProgress,
            onlyWrongWords: session.onlyWrongWords,
            wrongWordCount: session.wrongWordCount,
            onToggleWrongOnly: notifier.toggleWrongOnlyFilter,
            hideMasteredWords: session.hideMasteredWords,
            excludedWordCount: session.excludedWordCount,
            onToggleHideMastered: notifier.toggleHideMasteredWords,
          ),
          const SizedBox(height: AppDimensions.spacingSmall),
          SegmentedButton<VocabStudyMode>(
            segments: const <ButtonSegment<VocabStudyMode>>[
              ButtonSegment<VocabStudyMode>(
                value: VocabStudyMode.flashcard,
                label: Text('플래시카드'),
                icon: Icon(Icons.style_outlined),
              ),
              ButtonSegment<VocabStudyMode>(
                value: VocabStudyMode.multipleChoice,
                label: Text('4지선다 퀴즈'),
                icon: Icon(Icons.quiz_outlined),
              ),
            ],
            selected: <VocabStudyMode>{session.studyMode},
            onSelectionChanged: (selection) {
              if (selection.isNotEmpty) {
                notifier.setStudyMode(selection.first);
              }
            },
          ),
          const SizedBox(height: AppDimensions.spacingSmall),
          if (currentCard == null)
            Expanded(
              child: EmptyStateView(
                icon: Icons.check_circle_outline_rounded,
                title: _buildEmptyTitle(session),
                subtitle: _buildEmptySubtitle(session),
                action: _buildEmptyAction(session, notifier),
              ),
            )
          else ...<Widget>[
            LinearProgressIndicator(
              value: session.queue.isEmpty
                  ? 0
                  : session.currentIndex / session.queue.length,
              semanticsLabel:
                  '학습 진행률 (${session.currentIndex + 1} / ${session.queue.length})',
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Expanded(
              child: SingleChildScrollView(
                child: Builder(
                  builder: (cardContext) {
                    final bookmarkedIds =
                        ref.watch(bookmarkedWordIdsStreamProvider).value ??
                        const <String>{};
                    final isBookmarked = bookmarkedIds.contains(
                      currentCard.word.id,
                    );
                    final isTtsAvailable =
                        ref.watch(ttsAvailabilityProvider).value ?? false;
                    final ValueChanged<String>? onSpeakText = isTtsAvailable
                        ? (text) =>
                              unawaited(ref.read(ttsServiceProvider).speak(text))
                        : null;
                    Future<void> toggleBookmark() => ref
                        .read(bookmarkRepositoryProvider)
                        .setBookmarked(
                          itemType: BookmarkItemType.word,
                          itemId: currentCard.word.id,
                          isBookmarked: !isBookmarked,
                        );
                    return switch (session.studyMode) {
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
            switch (session.studyMode) {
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
        ],
      ),
      ),
      ),
    );
  }

  String _buildEmptyTitle(VocabTrackUiState currentSession) {
    if (currentSession.completedCount > 0) {
      return '이번 학습 세션을 마쳤습니다!';
    }
    if (currentSession.onlyWrongWords) {
      return '오답 복습할 단어가 없습니다';
    }
    return '학습할 단어가 없습니다';
  }

  String _buildEmptySubtitle(VocabTrackUiState currentSession) {
    if (currentSession.completedCount > 0) {
      if (currentSession.onlyWrongWords) {
        return '이번 세션에서 오답 단어 ${currentSession.completedCount}개를 복습했습니다.';
      }
      if (currentSession.remainingUnstudiedCount > 0) {
        return '이번 세션에서 ${currentSession.completedCount}개 단어를 학습했습니다.\n'
            '선택 범위에 미학습 단어 ${currentSession.remainingUnstudiedCount}개가 남아 있습니다.';
      }
      return '이번 세션에서 ${currentSession.completedCount}개 단어를 학습했습니다.\n'
          '원하시면 복습 예정일이 가까운 단어부터 계속 복습할 수 있습니다.';
    }
    if (currentSession.onlyWrongWords) {
      return '선택한 수준에서 틀린 기록이 있는 단어가 아직 없습니다.';
    }
    return '선택한 범위에 등록된 어휘 번들을 확인해 주세요.';
  }

  Widget? _buildEmptyAction(
    VocabTrackUiState currentSession,
    VocabTrackViewModel notifier,
  ) {
    if (currentSession.onlyWrongWords) {
      return FilledButton.icon(
        onPressed: currentSession.wrongWordCount > 0 &&
                currentSession.completedCount > 0
            ? notifier.loadMoreWords
            : notifier.toggleWrongOnlyFilter,
        icon: Icon(
          currentSession.wrongWordCount > 0 &&
                  currentSession.completedCount > 0
              ? Icons.refresh_rounded
              : Icons.arrow_back_rounded,
        ),
        label: Text(
          currentSession.wrongWordCount > 0 &&
                  currentSession.completedCount > 0
              ? '오답 다시 복습하기'
              : '전체 단어로 돌아가기',
        ),
      );
    }
    if (currentSession.totalWordsInLevels == 0) {
      return null;
    }
    return FilledButton.icon(
      onPressed: notifier.loadMoreWords,
      icon: const Icon(Icons.play_arrow_rounded),
      label: Text(
        currentSession.remainingUnstudiedCount > 0
            ? '다음 단어 더 학습하기'
            : '자유 복습 계속하기',
      ),
    );
  }
}
