import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/chunk_mistake_explainer.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 북마크 구문 끊어 읽기 집중 복습 세션의 불변 UI 상태 스냅샷입니다.
@immutable
final class SentenceBookmarkStudyUiState {
  /// [SentenceBookmarkStudyUiState] 인스턴스를 생성합니다.
  const SentenceBookmarkStudyUiState({
    required this.queue,
    required this.currentIndex,
    required this.activeBrush,
    required this.quizWordTokens,
    required this.assignedBuckets,
    required this.quizFeedback,
    required this.mistakeExplanations,
    this.completedCount = 0,
  });

  /// 복습 대상 구문 대기열.
  final List<GrammarSentence> queue;

  /// 현재 풀이 중인 구문 인덱스.
  final int currentIndex;

  /// 현재 선택된 구문 역할 브러시.
  final ChunkHighlightBucket activeBrush;

  /// 현재 구문을 공백 기준 개별 단어로 분해한 퀴즈 토큰 목록.
  final List<QuizWordToken> quizWordTokens;

  /// 사용자가 각 단어 인덱스에 지정한 구문 역할 매핑.
  final Map<int, ChunkHighlightBucket> assignedBuckets;

  /// 현재 구문의 채점 피드백 상태.
  final QuizFeedback quizFeedback;

  /// 오답 제출 시 표시할 청크 단위 오답 이유 해설 목록.
  final List<ChunkMistakeExplanation> mistakeExplanations;

  /// 현재 복습 세션에서 풀이 또는 해제 완료한 구문 수.
  final int completedCount;

  /// 현재 풀이 중인 구문 (큐가 비어 있거나 세션이 완료되었으면 `null`).
  GrammarSentence? get currentSentence =>
      currentIndex < queue.length ? queue[currentIndex] : null;

  /// 세션의 모든 대상 구문 복습을 마쳤는지 여부.
  bool get isSessionComplete => currentSentence == null;

  /// 채점 제출 가능 여부 (1개 이상의 단어를 칠했을 때 활성화).
  bool get canSubmitQuiz =>
      currentSentence != null && assignedBuckets.isNotEmpty;

  /// 변경된 필드만 반영한 새 불변 복사본을 반환합니다.
  SentenceBookmarkStudyUiState copyWith({
    List<GrammarSentence>? queue,
    int? currentIndex,
    ChunkHighlightBucket? activeBrush,
    List<QuizWordToken>? quizWordTokens,
    Map<int, ChunkHighlightBucket>? assignedBuckets,
    QuizFeedback? quizFeedback,
    List<ChunkMistakeExplanation>? mistakeExplanations,
    int? completedCount,
  }) {
    return SentenceBookmarkStudyUiState(
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      activeBrush: activeBrush ?? this.activeBrush,
      quizWordTokens: quizWordTokens ?? this.quizWordTokens,
      assignedBuckets: assignedBuckets ?? this.assignedBuckets,
      quizFeedback: quizFeedback ?? this.quizFeedback,
      mistakeExplanations: mistakeExplanations ?? this.mistakeExplanations,
      completedCount: completedCount ?? this.completedCount,
    );
  }
}

/// 선택한 북마크 구문으로 끊어 읽기 집중 복습 세션을 운영하는 [NotifierProvider]입니다.
final NotifierProvider<
  SentenceBookmarkStudyViewModel,
  SentenceBookmarkStudyUiState
>
sentenceBookmarkStudyViewModelProvider =
    NotifierProvider<
      SentenceBookmarkStudyViewModel,
      SentenceBookmarkStudyUiState
    >(SentenceBookmarkStudyViewModel.new);

/// 선택한 북마크 구문 목록을 끊어 읽기 하이라이트 퀴즈로 복습하고,
/// 채점 기록 저장 및 즉시 북마크 해제(오답 소거 루프)를 처리하는 ViewModel입니다.
final class SentenceBookmarkStudyViewModel
    extends Notifier<SentenceBookmarkStudyUiState> {
  @override
  SentenceBookmarkStudyUiState build() {
    return const SentenceBookmarkStudyUiState(
      queue: <GrammarSentence>[],
      currentIndex: 0,
      activeBrush: ChunkHighlightBucket.subject,
      quizWordTokens: <QuizWordToken>[],
      assignedBuckets: <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: <ChunkMistakeExplanation>[],
    );
  }

  /// 지정한 [sentences] 목록으로 새 끊어 읽기 복습 세션을 시작합니다.
  ///
  /// [initialIndex]를 지정하면 해당 문장부터 바로 풀이를 시작합니다.
  void startSession({
    required List<GrammarSentence> sentences,
    int initialIndex = 0,
  }) {
    unawaited(ref.read(ttsServiceProvider).stop());
    final clampedIndex = sentences.isEmpty
        ? 0
        : initialIndex.clamp(0, sentences.length - 1);
    final firstSentence = sentences.isNotEmpty ? sentences[clampedIndex] : null;

    state = SentenceBookmarkStudyUiState(
      queue: List<GrammarSentence>.unmodifiable(sentences),
      currentIndex: clampedIndex,
      activeBrush: ChunkHighlightBucket.subject,
      quizWordTokens: firstSentence == null
          ? const <QuizWordToken>[]
          : tokenizeSentenceForQuiz(firstSentence),
      assignedBuckets: const <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
      completedCount: 0,
    );
  }

  /// 끊어 읽기 퀴즈에서 활성 역할 브러시를 변경합니다.
  void selectBrush(ChunkHighlightBucket brush) {
    if (state.activeBrush == brush) {
      return;
    }
    state = state.copyWith(activeBrush: brush);
  }

  /// 끊어 읽기 퀴즈에서 [wordIndex] 위치의 단어에 현재 브러시를 칠하거나 해제합니다.
  void toggleWordAssignment(int wordIndex) {
    if (state.quizFeedback == QuizFeedback.correct) {
      return;
    }
    final nextAssigned = Map<int, ChunkHighlightBucket>.of(
      state.assignedBuckets,
    );
    if (nextAssigned[wordIndex] == state.activeBrush) {
      nextAssigned.remove(wordIndex);
    } else {
      nextAssigned[wordIndex] = state.activeBrush;
    }
    state = state.copyWith(
      assignedBuckets: Map<int, ChunkHighlightBucket>.unmodifiable(
        nextAssigned,
      ),
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
    );
  }

  /// 현재 구문의 칠하기 선택을 모두 초기화합니다.
  void resetQuizAssignments() {
    state = state.copyWith(
      assignedBuckets: const <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
    );
  }

  /// 사용자가 칠한 구문 역할을 채점하고 [GrammarAttempt] 및 일별 학습 기록을 저장합니다.
  Future<void> submitChunkingQuiz() async {
    final currentSentence = state.currentSentence;
    if (currentSentence == null || !state.canSubmitQuiz) {
      return;
    }

    final isAllCorrect = evaluateChunkingQuiz(
      wordTokens: state.quizWordTokens,
      assignedBuckets: state.assignedBuckets,
    );

    final saved = await _saveAttemptRecord(
      sentenceId: currentSentence.id,
      isCorrect: isAllCorrect,
    );
    if (!saved) {
      return;
    }

    final explanations = isAllCorrect
        ? const <ChunkMistakeExplanation>[]
        : explainChunkMistakes(
            sentence: currentSentence,
            wordTokens: state.quizWordTokens,
            assignedBuckets: state.assignedBuckets,
          );

    state = state.copyWith(
      quizFeedback: isAllCorrect
          ? QuizFeedback.correct
          : QuizFeedback.incorrect,
      mistakeExplanations: explanations,
    );
  }

  /// 다음 북마크 구문으로 이동합니다. 마지막 구문이었다면 세션을 완료하고 자동 백업을 시도합니다.
  void moveToNextSentence() {
    unawaited(ref.read(ttsServiceProvider).stop());
    if (state.currentSentence == null) {
      return;
    }

    final nextIndex = state.currentIndex + 1;
    final nextSentence = nextIndex < state.queue.length
        ? state.queue[nextIndex]
        : null;

    state = state.copyWith(
      currentIndex: nextIndex,
      quizWordTokens: nextSentence == null
          ? const <QuizWordToken>[]
          : tokenizeSentenceForQuiz(nextSentence),
      assignedBuckets: const <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
      completedCount: state.completedCount + 1,
    );

    if (nextSentence == null) {
      unawaited(ref.read(autoSyncCoordinatorProvider).syncIfPending());
    }
  }

  /// 현재 복습 중인 구문의 북마크를 해제(오답 소거)하고, 인덱스 꼬임 없이 다음 구문으로 전환합니다.
  Future<void> removeCurrentBookmark() async {
    unawaited(ref.read(ttsServiceProvider).stop());
    final targetSentence = state.currentSentence;
    if (targetSentence == null) {
      return;
    }

    final removeResult = await ref
        .read(bookmarkRepositoryProvider)
        .setBookmarked(
          itemType: BookmarkItemType.sentence,
          itemId: targetSentence.id,
          isBookmarked: false,
        );
    switch (removeResult) {
      case Ok():
        break;
      case Error():
        return;
    }

    ref.invalidate(sentenceBookmarksViewModelProvider);
    ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();

    final remainingQueue = List<GrammarSentence>.of(state.queue)
      ..removeAt(state.currentIndex);
    final nextIndex = state.currentIndex < remainingQueue.length
        ? state.currentIndex
        : remainingQueue.length;
    final nextSentence = nextIndex < remainingQueue.length
        ? remainingQueue[nextIndex]
        : null;

    state = state.copyWith(
      queue: List<GrammarSentence>.unmodifiable(remainingQueue),
      currentIndex: nextIndex,
      quizWordTokens: nextSentence == null
          ? const <QuizWordToken>[]
          : tokenizeSentenceForQuiz(nextSentence),
      assignedBuckets: const <int, ChunkHighlightBucket>{},
      quizFeedback: QuizFeedback.pending,
      mistakeExplanations: const <ChunkMistakeExplanation>[],
      completedCount: state.completedCount + 1,
    );

    if (nextSentence == null) {
      unawaited(ref.read(autoSyncCoordinatorProvider).syncIfPending());
    }
  }

  /// 남아 있는 대기열의 첫 문장부터 다시 복습합니다.
  void restartSession() {
    startSession(sentences: state.queue);
  }

  Future<bool> _saveAttemptRecord({
    required String sentenceId,
    required bool isCorrect,
  }) async {
    final grammarRepository = ref.read(grammarRepositoryProvider);
    final existingMapResult = await grammarRepository
        .getAllAttemptsBySentenceId();
    final existingAttempt = switch (existingMapResult) {
      Ok(:final value) => value[sentenceId],
      Error() => null,
    };
    final now = DateTime.now().toUtc();
    final previousWrongCount = existingAttempt?.wrongCount ?? 0;

    final saveResult = await grammarRepository.saveAttempt(
      GrammarAttempt(
        sentenceId: sentenceId,
        isCorrect: isCorrect,
        wrongCount: isCorrect ? previousWrongCount : previousWrongCount + 1,
        lastAttemptedAt: now,
        updatedAt: now,
      ),
    );
    switch (saveResult) {
      case Ok():
        final activityResult = await ref
            .read(userActivityRepositoryProvider)
            .recordStudyActivity(studiedAt: DateTime.now(), grammarDelta: 1);
        switch (activityResult) {
          case Ok():
            break;
          case Error():
            // 일별 활동 로그 기록 실패는 핵심 구문 풀이 저장을 막지 않습니다.
            break;
        }
        ref.read(autoSyncCoordinatorProvider).scheduleDebouncedBackup();
        return true;
      case Error():
        return false;
    }
  }
}
