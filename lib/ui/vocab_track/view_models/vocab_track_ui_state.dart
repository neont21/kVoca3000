import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// Track 1 단어 학습 화면의 학습 모드입니다.
enum VocabStudyMode {
  /// 단어를 보고 뜻을 떠올린 뒤 FSRS-5 4단계로 자가 평가하는 플래시카드 모드.
  flashcard,

  /// 4개 보기 중 정답 한국어 뜻을 고르는 객관식 퀴즈 모드.
  multipleChoice,
}

/// Track 1 객관식 퀴즈의 단일 선택지 모델입니다.
@immutable
final class VocabQuizOption {
  /// [VocabQuizOption] 인스턴스를 생성합니다.
  const VocabQuizOption({
    required this.wordId,
    required this.label,
    required this.isCorrect,
  });

  /// 해당 보기의 출처 단어 식별자.
  final String wordId;

  /// 선택지에 표시할 한국어 뜻 요약 문자열.
  final String label;

  /// 현재 문제의 정답 보기인지 여부.
  final bool isCorrect;
}

/// Track 1 플래시카드 및 객관식 퀴즈 한 문항을 구성하는 불변 학습 항목 모델입니다.
@immutable
final class VocabStudyCard {
  /// [VocabStudyCard] 인스턴스를 생성합니다.
  const VocabStudyCard({
    required this.word,
    required this.progress,
    this.exampleSentence,
  });

  /// 학습 대상 기본 어휘.
  final Word word;

  /// 해당 단어의 현재 FSRS-5 학습 진도 (미학습 시 초기 상태).
  final StudyProgress progress;

  /// 단어에 연결된 어휘 통제 예문 (선택).
  final GrammarSentence? exampleSentence;
}

/// Track 1 수준별 단어 학습 화면의 불변 상태 스냅샷입니다.
@immutable
final class VocabTrackUiState {
  /// [VocabTrackUiState] 인스턴스를 생성합니다.
  const VocabTrackUiState({
    required this.selectedLevels,
    required this.onlyWrongWords,
    required this.wrongWordCount,
    required this.hideMasteredWords,
    required this.excludedWordCount,
    required this.studyMode,
    required this.queue,
    required this.currentIndex,
    required this.isRevealed,
    required this.intervalPreviews,
    required this.completedCount,
    required this.quizOptions,
    required this.selectedOptionIndex,
    required this.remainingUnstudiedCount,
    required this.totalWordsInLevels,
  });

  /// 현재 선택된 수준 범위 필터 집합.
  final Set<WordLevel> selectedLevels;

  /// 미해결 오답 단어만 필터링해서 복습하는지 여부.
  final bool onlyWrongWords;

  /// 선택 수준 내 미해결 오답 단어 수.
  final int wrongWordCount;

  /// `확실함`/`쉬움`으로 표시한 단어를 향후 학습에서 완전히 숨길지 여부 (기본값: `false`).
  final bool hideMasteredWords;

  /// 선택 수준 내 확실히 아는 단어로 제외(`isExcluded == true`)된 단어 수.
  final int excludedWordCount;

  /// 현재 활성화된 학습 모드 (플래시카드 / 4지선다 퀴즈).
  final VocabStudyMode studyMode;

  /// 현재 세션에 배정된 학습 카드 큐 (복습 도래 우선 + 신규 단어).
  final List<VocabStudyCard> queue;

  /// 현재 표시 중인 카드 인덱스.
  final int currentIndex;

  /// 현재 플래시카드의 뒷면(뜻·예문·FSRS 평점) 공개 여부.
  final bool isRevealed;

  /// 현재 카드에 대한 FSRS 4단계 평점별 예상 다음 복습 대기 시간.
  final Map<ReviewRating, Duration> intervalPreviews;

  /// 이번 세션에서 평점 또는 퀴즈를 완료한 카드 수.
  final int completedCount;

  /// 현재 카드의 4지선다 퀴즈 보기 목록.
  final List<VocabQuizOption> quizOptions;

  /// 객관식 퀴즈에서 사용자가 선택한 보기 인덱스. 미응답이면 `null`입니다.
  final int? selectedOptionIndex;

  /// 현재 세션 큐 외에 선택 수준에 남아 있는 미학습 단어 수.
  final int remainingUnstudiedCount;

  /// 현재 선택된 수준 범위에 포함된 전체 단어 수.
  final int totalWordsInLevels;

  /// 현재 학습 중인 카드. 큐가 비었거나 세션을 마쳤으면 `null`입니다.
  VocabStudyCard? get currentCard =>
      currentIndex < queue.length ? queue[currentIndex] : null;

  /// 세션에 남은 카드가 있는지 여부.
  bool get hasMoreCards => currentCard != null;

  /// 현재 세션에서 1문제 이상 학습을 시작했고 아직 세션을 마치지 않았는지 여부.
  ///
  /// 진행 중인 세션의 큐와 프로그레스바가 초기화되지 않도록 단어 수준 필터를 잠글 때 사용합니다.
  bool get isSessionInProgress =>
      (completedCount > 0 || hasAnsweredQuiz) && hasMoreCards;

  /// 객관식 퀴즈 응답이 완료되었는지 여부.
  bool get hasAnsweredQuiz => selectedOptionIndex != null;

  /// 객관식 퀴즈에서 사용자가 정답을 선택했는지 여부.
  bool get isSelectedOptionCorrect {
    final index = selectedOptionIndex;
    if (index == null || index < 0 || index >= quizOptions.length) {
      return false;
    }
    return quizOptions[index].isCorrect;
  }

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  VocabTrackUiState copyWith({
    Set<WordLevel>? selectedLevels,
    bool? onlyWrongWords,
    int? wrongWordCount,
    bool? hideMasteredWords,
    int? excludedWordCount,
    VocabStudyMode? studyMode,
    List<VocabStudyCard>? queue,
    int? currentIndex,
    bool? isRevealed,
    Map<ReviewRating, Duration>? intervalPreviews,
    int? completedCount,
    List<VocabQuizOption>? quizOptions,
    int? selectedOptionIndex,
    bool clearSelectedOption = false,
    int? remainingUnstudiedCount,
    int? totalWordsInLevels,
  }) {
    return VocabTrackUiState(
      selectedLevels: selectedLevels ?? this.selectedLevels,
      onlyWrongWords: onlyWrongWords ?? this.onlyWrongWords,
      wrongWordCount: wrongWordCount ?? this.wrongWordCount,
      hideMasteredWords: hideMasteredWords ?? this.hideMasteredWords,
      excludedWordCount: excludedWordCount ?? this.excludedWordCount,
      studyMode: studyMode ?? this.studyMode,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isRevealed: isRevealed ?? this.isRevealed,
      intervalPreviews: intervalPreviews ?? this.intervalPreviews,
      completedCount: completedCount ?? this.completedCount,
      quizOptions: quizOptions ?? this.quizOptions,
      selectedOptionIndex: clearSelectedOption
          ? null
          : (selectedOptionIndex ?? this.selectedOptionIndex),
      remainingUnstudiedCount:
          remainingUnstudiedCount ?? this.remainingUnstudiedCount,
      totalWordsInLevels: totalWordsInLevels ?? this.totalWordsInLevels,
    );
  }
}
