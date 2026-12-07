import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/chunk_mistake_explainer.dart';

/// 끊어 읽기 하이라이트 퀴즈에서 사용자가 선택하는 4가지 구문 역할 브러시입니다.
enum ChunkHighlightBucket {
  /// 주어(S).
  subject(displayLabel: '주어(S)'),

  /// 동사(V).
  verb(displayLabel: '동사(V)'),

  /// 목적어 또는 보어(O/C).
  objectComplement(displayLabel: '목적어·보어(O/C)'),

  /// 수식어구 `( ... )`.
  modifier(displayLabel: '(수식어구)');

  const ChunkHighlightBucket({required this.displayLabel});

  /// UI 팔레트 및 피드백에 표시할 역할 라벨.
  final String displayLabel;

  /// 도메인 [ChunkRole]을 4가지 하이라이트 역할 버킷으로 매핑합니다.
  static ChunkHighlightBucket fromChunkRole(ChunkRole role) {
    return switch (role) {
      ChunkRole.subject => ChunkHighlightBucket.subject,
      ChunkRole.verb => ChunkHighlightBucket.verb,
      ChunkRole.object ||
      ChunkRole.complement => ChunkHighlightBucket.objectComplement,
      ChunkRole.modifier => ChunkHighlightBucket.modifier,
    };
  }
}

/// Track 2 끊어 읽기 하이라이트 퀴즈의 제출 판정 상태입니다.
enum QuizFeedback {
  /// 아직 정답을 제출하지 않은 상태.
  pending,

  /// 모든 구문 역할을 정확히 맞힌 상태.
  correct,

  /// 일부 구문 역할이 틀려 확인·재도전이 필요한 상태.
  incorrect,
}

/// 끊어 읽기 하이라이트 퀴즈에서 단어 단위로 표시되는 불변 토큰 모델입니다.
@immutable
final class QuizWordToken {
  /// [QuizWordToken] 인스턴스를 생성합니다.
  const QuizWordToken({
    required this.index,
    required this.text,
    required this.expectedBucket,
    required this.chunkIndex,
  });

  /// 문장 내 단어 순서 인덱스.
  final int index;

  /// 화면에 표시할 개별 단어 텍스트.
  final String text;

  /// 이 단어가 속한 정답 구문 역할. 어떤 청크에도 속하지 않으면 `null`입니다.
  final ChunkHighlightBucket? expectedBucket;

  /// 이 단어가 속한 `sentence.chunks` 인덱스. 어떤 청크에도 속하지 않으면 `null`입니다.
  final int? chunkIndex;
}

/// 단일 문법 카테고리의 완료·전체·오답 문장 수 요약 모델입니다.
@immutable
final class GrammarCategoryProgress {
  /// [GrammarCategoryProgress] 인스턴스를 생성합니다.
  const GrammarCategoryProgress({
    required this.totalCount,
    required this.masteredCount,
    required this.wrongCount,
  });

  /// 해당 카테고리의 끊어 읽기 퀴즈 대상 전체 문장 수.
  final int totalCount;

  /// 최근 풀이에서 정답으로 완료한 문장 수.
  final int masteredCount;

  /// 최근 풀이가 오답으로 남아 있는 미해결 문장 수.
  final int wrongCount;

  /// 카테고리 완료 비율 (`0.0 ~ 1.0`).
  double get masteryRatio => totalCount == 0 ? 0 : masteredCount / totalCount;
}

/// Track 2 단어 연계 구문·문법 끊어 읽기 퀴즈 화면의 불변 상태 스냅샷입니다.
@immutable
final class GrammarTrackUiState {
  /// [GrammarTrackUiState] 인스턴스를 생성합니다.
  const GrammarTrackUiState({
    required this.selectedCategories,
    required this.onlyWrongSentences,
    required this.wrongSentenceCount,
    required this.recommendations,
    required this.currentIndex,
    required this.activeBrush,
    required this.quizWordTokens,
    required this.assignedBuckets,
    required this.quizFeedback,
    required this.mistakeExplanations,
    required this.masteredCount,
    required this.totalSentenceCount,
    this.categoryProgress =
        const <GrammarCategory, GrammarCategoryProgress>{},
  });

  /// 현재 선택된 문법 카테고리 필터 (전체 8대 카테고리 기본 선택).
  final Set<GrammarCategory> selectedCategories;

  /// 누적 오답 이력이 있는 구문만 필터링해서 복습하는지 여부.
  final bool onlyWrongSentences;

  /// 선택 카테고리 내 누적 오답 이력이 있는 구문 수.
  final int wrongSentenceCount;

  /// 현재 학습 큐에 배치된 추천 구문 목록 (미풀이·오답 우선).
  final List<RecommendedGrammarSentence> recommendations;

  /// 현재 학습 중인 추천 문장 인덱스.
  final int currentIndex;

  /// 끊어 읽기 퀴즈에서 현재 선택된 역할 브러시.
  final ChunkHighlightBucket activeBrush;

  /// 현재 문장을 단어 단위로 분해한 퀴즈 토큰 목록.
  final List<QuizWordToken> quizWordTokens;

  /// 끊어 읽기 퀴즈에서 사용자가 각 단어 인덱스에 지정한 역할 매핑.
  final Map<int, ChunkHighlightBucket> assignedBuckets;

  /// 현재 문장의 끊어 읽기 퀴즈 판정 상태.
  final QuizFeedback quizFeedback;

  /// 오답 제출 시 틀린 모든 구문 청크에 대해 자동 생성된 오답 이유 목록.
  final List<ChunkMistakeExplanation> mistakeExplanations;

  /// 선택 카테고리 내에서 정답으로 완료한 구문 문장 수.
  final int masteredCount;

  /// 선택 카테고리 내 끊어 읽기 퀴즈 대상 전체 문장 수.
  final int totalSentenceCount;

  /// 8대 문법 카테고리별 전체·완료·오답 문장 수 요약 (4단계 로드맵 필터 시트용).
  final Map<GrammarCategory, GrammarCategoryProgress> categoryProgress;

  /// 현재 표시 중인 추천 구문 항목. 목록이 비었으면 `null`입니다.
  RecommendedGrammarSentence? get currentItem =>
      currentIndex < recommendations.length
      ? recommendations[currentIndex]
      : null;

  /// 현재 문장에 끊어 읽기 퀴즈로 풀 수 있는 청크 메타데이터가 있는지 여부.
  bool get hasChunks =>
      currentItem != null && currentItem!.sentence.chunks.isNotEmpty;

  /// 하나 이상의 단어에 역할을 지정해 정답 제출이 가능한 상태인지 여부.
  bool get canSubmitQuiz => hasChunks && assignedBuckets.isNotEmpty;

  /// 사용자가 현재 문장을 풀이 중인지 여부 (백그라운드 자동 갱신 방지용).
  bool get isActivelyStudying => assignedBuckets.isNotEmpty;

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  GrammarTrackUiState copyWith({
    Set<GrammarCategory>? selectedCategories,
    bool? onlyWrongSentences,
    int? wrongSentenceCount,
    List<RecommendedGrammarSentence>? recommendations,
    int? currentIndex,
    ChunkHighlightBucket? activeBrush,
    List<QuizWordToken>? quizWordTokens,
    Map<int, ChunkHighlightBucket>? assignedBuckets,
    QuizFeedback? quizFeedback,
    List<ChunkMistakeExplanation>? mistakeExplanations,
    int? masteredCount,
    int? totalSentenceCount,
    Map<GrammarCategory, GrammarCategoryProgress>? categoryProgress,
  }) {
    return GrammarTrackUiState(
      selectedCategories: selectedCategories ?? this.selectedCategories,
      onlyWrongSentences: onlyWrongSentences ?? this.onlyWrongSentences,
      wrongSentenceCount: wrongSentenceCount ?? this.wrongSentenceCount,
      recommendations: recommendations ?? this.recommendations,
      currentIndex: currentIndex ?? this.currentIndex,
      activeBrush: activeBrush ?? this.activeBrush,
      quizWordTokens: quizWordTokens ?? this.quizWordTokens,
      assignedBuckets: assignedBuckets ?? this.assignedBuckets,
      quizFeedback: quizFeedback ?? this.quizFeedback,
      mistakeExplanations: mistakeExplanations ?? this.mistakeExplanations,
      masteredCount: masteredCount ?? this.masteredCount,
      totalSentenceCount: totalSentenceCount ?? this.totalSentenceCount,
      categoryProgress: categoryProgress ?? this.categoryProgress,
    );
  }
}

/// 문장을 공백 기준 개별 단어 토큰으로 분해하고, 각 단어에 매칭되는 정답 구문 역할과 청크 인덱스를 계산합니다.
List<QuizWordToken> tokenizeSentenceForQuiz(GrammarSentence sentence) {
  final matches = RegExp(r'\S+').allMatches(sentence.englishText);
  final tokens = <QuizWordToken>[];
  var wordIndex = 0;

  for (final match in matches) {
    final rawText = match.group(0)!;
    final (coreStart, coreEnd) = _trimPunctuationSpan(
      text: rawText,
      startOffset: match.start,
    );
    ChunkHighlightBucket? expectedBucket;
    int? matchedChunkIndex;
    for (var index = 0; index < sentence.chunks.length; index++) {
      final chunk = sentence.chunks[index];
      if (chunk.startIndex < coreEnd && chunk.endIndex > coreStart) {
        expectedBucket = ChunkHighlightBucket.fromChunkRole(chunk.role);
        matchedChunkIndex = index;
        break;
      }
    }
    tokens.add(
      QuizWordToken(
        index: wordIndex,
        text: rawText,
        expectedBucket: expectedBucket,
        chunkIndex: matchedChunkIndex,
      ),
    );
    wordIndex += 1;
  }

  return List<QuizWordToken>.unmodifiable(tokens);
}

/// 사용자가 단어별로 지정한 구문 역할([assignedBuckets])이 정답 토큰([wordTokens])과 모두 일치하는지 채점합니다.
bool evaluateChunkingQuiz({
  required List<QuizWordToken> wordTokens,
  required Map<int, ChunkHighlightBucket> assignedBuckets,
}) {
  for (final token in wordTokens) {
    final assigned = assignedBuckets[token.index];
    if (token.expectedBucket != null && assigned != token.expectedBucket) {
      return false;
    }
    if (token.expectedBucket == null && assigned != null) {
      return false;
    }
  }
  return true;
}

(int, int) _trimPunctuationSpan({
  required String text,
  required int startOffset,
}) {
  const punctuation = '.,!?;:"\'()';
  var localStart = 0;
  var localEnd = text.length;
  while (localStart < localEnd && punctuation.contains(text[localStart])) {
    localStart += 1;
  }
  while (localEnd > localStart && punctuation.contains(text[localEnd - 1])) {
    localEnd -= 1;
  }
  if (localStart >= localEnd) {
    return (startOffset, startOffset + text.length);
  }
  return (startOffset + localStart, startOffset + localEnd);
}
