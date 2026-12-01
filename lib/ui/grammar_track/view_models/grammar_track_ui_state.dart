import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';

/// Track 2 어순 배열 퀴즈의 제출 판정 상태입니다.
enum QuizFeedback {
  /// 아직 정답을 제출하지 않은 상태.
  pending,

  /// 어순을 정확히 맞힌 상태.
  correct,

  /// 어순이 틀려 재도전이 필요한 상태.
  incorrect,
}

/// Track 2 단어 연계 구문·문법 학습 화면의 불변 상태 스냅샷입니다.
@immutable
final class GrammarTrackUiState {
  /// [GrammarTrackUiState] 인스턴스를 생성합니다.
  const GrammarTrackUiState({
    required this.selectedCategories,
    required this.recommendations,
    required this.currentIndex,
    required this.showChunking,
    required this.shuffledTokens,
    required this.selectedTokenIndices,
    required this.quizFeedback,
  });

  /// 현재 선택된 문법 카테고리 필터 (비어 있으면 전체 8대 카테고리).
  final Set<GrammarCategory> selectedCategories;

  /// Track 1 연계 우선순위 순으로 정렬된 추천 구문 목록.
  final List<RecommendedGrammarSentence> recommendations;

  /// 현재 학습 중인 추천 문장 인덱스.
  final int currentIndex;

  /// 끊어 읽기(주어·동사·목적어·보어 하이라이트 및 수식어구 괄호) 활성화 여부.
  final bool showChunking;

  /// 현재 문장의 어순 배열 퀴즈용으로 섞어 둔 토큰 목록.
  final List<String> shuffledTokens;

  /// 사용자가 순서대로 탭한 `shuffledTokens`의 인덱스 목록.
  final List<int> selectedTokenIndices;

  /// 현재 문장의 어순 배열 퀴즈 판정 상태.
  final QuizFeedback quizFeedback;

  /// 현재 표시 중인 추천 구문 항목. 목록이 비었으면 `null`입니다.
  RecommendedGrammarSentence? get currentItem =>
      currentIndex < recommendations.length
      ? recommendations[currentIndex]
      : null;

  /// 사용자가 조합한 토큰 문자열 목록.
  List<String> get assembledTokens => selectedTokenIndices
      .map((tokenIndex) => shuffledTokens[tokenIndex])
      .toList(growable: false);

  /// 모든 토큰을 배치해 정답 제출이 가능한 상태인지 여부.
  bool get canSubmitQuiz =>
      shuffledTokens.isNotEmpty &&
      selectedTokenIndices.length == shuffledTokens.length;

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  GrammarTrackUiState copyWith({
    Set<GrammarCategory>? selectedCategories,
    List<RecommendedGrammarSentence>? recommendations,
    int? currentIndex,
    bool? showChunking,
    List<String>? shuffledTokens,
    List<int>? selectedTokenIndices,
    QuizFeedback? quizFeedback,
  }) {
    return GrammarTrackUiState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      recommendations: recommendations ?? this.recommendations,
      currentIndex: currentIndex ?? this.currentIndex,
      showChunking: showChunking ?? this.showChunking,
      shuffledTokens: shuffledTokens ?? this.shuffledTokens,
      selectedTokenIndices: selectedTokenIndices ?? this.selectedTokenIndices,
      quizFeedback: quizFeedback ?? this.quizFeedback,
    );
  }
}