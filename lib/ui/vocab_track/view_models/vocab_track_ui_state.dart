import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// Track 1 플래시카드 한 장을 구성하는 불변 학습 항목 모델입니다.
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
    required this.queue,
    required this.currentIndex,
    required this.isRevealed,
    required this.intervalPreviews,
    required this.completedCount,
  });

  /// 현재 선택된 수준 범위 필터 집합.
  final Set<WordLevel> selectedLevels;

  /// 현재 세션에 배정된 학습 카드 큐 (복습 도래 우선 + 신규 단어).
  final List<VocabStudyCard> queue;

  /// 현재 표시 중인 카드 인덱스.
  final int currentIndex;

  /// 현재 플래시카드의 뒷면(뜻·예문·FSRS 평점) 공개 여부.
  final bool isRevealed;

  /// 현재 카드에 대한 FSRS 4단계 평점별 예상 다음 복습 대기 시간.
  final Map<ReviewRating, Duration> intervalPreviews;

  /// 이번 세션에서 평점을 완료한 카드 수.
  final int completedCount;

  /// 현재 학습 중인 카드. 큐가 비었거나 세션을 마쳤으면 `null`입니다.
  VocabStudyCard? get currentCard =>
      currentIndex < queue.length ? queue[currentIndex] : null;

  /// 세션에 남은 카드가 있는지 여부.
  bool get hasMoreCards => currentCard != null;

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  VocabTrackUiState copyWith({
    Set<WordLevel>? selectedLevels,
    List<VocabStudyCard>? queue,
    int? currentIndex,
    bool? isRevealed,
    Map<ReviewRating, Duration>? intervalPreviews,
    int? completedCount,
  }) {
    return VocabTrackUiState(
      selectedLevels: selectedLevels ?? this.selectedLevels,
      queue: queue ?? this.queue,
      currentIndex: currentIndex ?? this.currentIndex,
      isRevealed: isRevealed ?? this.isRevealed,
      intervalPreviews: intervalPreviews ?? this.intervalPreviews,
      completedCount: completedCount ?? this.completedCount,
    );
  }
}
