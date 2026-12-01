import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';

/// 끊어 읽기 퀴즈에서 틀린 단일 구문 청크에 대한 오답 이유 설명 모델입니다.
@immutable
final class ChunkMistakeExplanation {
  /// [ChunkMistakeExplanation] 인스턴스를 생성합니다.
  const ChunkMistakeExplanation({
    required this.segmentText,
    required this.expectedBucket,
    required this.message,
  });

  /// 문장에서 추출한 정답 구문 덩어리 원문.
  final String segmentText;

  /// 이 구문 덩어리의 정답 하이라이트 역할.
  final ChunkHighlightBucket expectedBucket;

  /// 사용자가 왜 틀렸는지 설명하는 한국어 안내 문구.
  final String message;
}

/// 사용자의 단어별 칠하기 결과([assignedBuckets])를 정답 청크 단위로 비교해
/// 틀린 모든 구문 덩어리의 오답 원인을 문장 순서대로 생성합니다.
///
/// 오답 유형을 3가지로 분기해 자연스러운 해설을 만듭니다:
/// 1. 덩어리 전체 누락
/// 2. 덩어리 전체를 다른 역할로 오분류
/// 3. 하나의 덩어리를 쪼개서 일부만 맞히거나 서로 다른 역할로 섞어 표기
List<ChunkMistakeExplanation> explainChunkMistakes({
  required GrammarSentence sentence,
  required List<QuizWordToken> wordTokens,
  required Map<int, ChunkHighlightBucket> assignedBuckets,
}) {
  final explanations = <ChunkMistakeExplanation>[];

  for (var chunkIndex = 0; chunkIndex < sentence.chunks.length; chunkIndex++) {
    final chunk = sentence.chunks[chunkIndex];
    final expectedBucket = ChunkHighlightBucket.fromChunkRole(chunk.role);
    final chunkWords = wordTokens
        .where((token) => token.chunkIndex == chunkIndex)
        .toList(growable: false);
    if (chunkWords.isEmpty) {
      continue;
    }

    final safeStart = chunk.startIndex.clamp(0, sentence.englishText.length);
    final safeEnd = chunk.endIndex.clamp(safeStart, sentence.englishText.length);
    final segmentText = sentence.englishText.substring(safeStart, safeEnd);

    final assignedPerWord = chunkWords
        .map((token) => assignedBuckets[token.index])
        .toList(growable: false);
    final allCorrect = assignedPerWord.every(
      (assigned) => assigned == expectedBucket,
    );
    if (allCorrect) {
      continue;
    }

    final roleDescription = _describeRoleWithLabel(expectedBucket, chunk.label);
    final noneAssigned = assignedPerWord.every((assigned) => assigned == null);

    if (noneAssigned) {
      explanations.add(
        ChunkMistakeExplanation(
          segmentText: segmentText,
          expectedBucket: expectedBucket,
          message: '"$segmentText" 부분은 선택하지 않았지만, $roleDescription입니다.',
        ),
      );
      continue;
    }

    final nonNullAssignedSet = assignedPerWord
        .whereType<ChunkHighlightBucket>()
        .toSet();
    final allAssignedSameWrong =
        assignedPerWord.every((assigned) => assigned != null) &&
        nonNullAssignedSet.length == 1 &&
        nonNullAssignedSet.first != expectedBucket;

    if (allAssignedSameWrong) {
      final wrongBucket = nonNullAssignedSet.first;
      explanations.add(
        ChunkMistakeExplanation(
          segmentText: segmentText,
          expectedBucket: expectedBucket,
          message:
              '"$segmentText" 부분은 ${wrongBucket.displayLabel}로 표시했지만, '
              '$roleDescription입니다.',
        ),
      );
      continue;
    }

    // 하나의 구문 덩어리를 쪼개서 일부만 맞히거나 섞어 표기한 경우
    final detailParts = <String>[];
    for (final token in chunkWords) {
      final assigned = assignedBuckets[token.index];
      if (assigned == expectedBucket) {
        continue;
      }
      if (assigned == null) {
        detailParts.add('"${token.text}" 미선택');
      } else {
        detailParts.add('"${token.text}" → ${assigned.displayLabel}');
      }
    }
    final detailSummary = detailParts.take(3).join(', ');
    final overflowSuffix = detailParts.length > 3
        ? ' 외 ${detailParts.length - 3}단어'
        : '';

    explanations.add(
      ChunkMistakeExplanation(
        segmentText: segmentText,
        expectedBucket: expectedBucket,
        message:
            '"$segmentText" 부분은 쪼개지 않고 하나의 $roleDescription 덩어리로 묶어야 합니다. '
            '($detailSummary$overflowSuffix)',
      ),
    );
  }

  return List<ChunkMistakeExplanation>.unmodifiable(explanations);
}

String _describeRoleWithLabel(ChunkHighlightBucket bucket, String label) {
  final normalizedLabel = label.trim();
  return switch (normalizedLabel) {
    '가주어' => '형식상 주어 역할을 하는 가주어(S)',
    '진주어' => '가주어에 대응하는 진짜 주어인 진주어(S)',
    '유도부사' => '문장을 이끄는 유도부사(S)',
    '주어절' => '문장 전체의 주어가 되는 주어절(S)',
    '수식(관계절)' => '앞 명사를 꾸며 주는 관계절이므로 (수식어구)',
    '수식(분사구문)' => '주절에 부가 상황을 더하는 분사구문이므로 (수식어구)',
    '수식(전치사구)' => '전치사와 명사가 결합해 문장을 꾸미는 전치사구이므로 (수식어구)',
    '수식(행위자)' => '수동태의 행위자를 나타내는 전치사구이므로 (수식어구)',
    '수식(부사절)' => '시간·이유·배경 등을 덧붙이는 부사절이므로 (수식어구)',
    '수식(조건절)' => '조건·가정을 나타내는 부사절이므로 (수식어구)',
    '수식(동격절)' => '앞 명사의 내용을 풀어 설명하는 동격절이므로 (수식어구)',
    '수식(분사)' => '앞 명사를 뒤에서 꾸며 주는 분사구이므로 (수식어구)',
    '수식(부사)' || '수식(장소)' || '수식(범위)' => '동사나 문장을 꾸미는 부사(구)이므로 (수식어구)',
    'V(수동)' => 'be + 과거분사 형태의 수동태 동사(V)',
    'V(조동사)' => '조동사와 본동사가 결합된 동사(V)',
    'V(완료)' || 'V(미래완료)' || 'V(조동사·완료)' => '완료 시제를 이루는 동사(V)',
    'V(진행)' => '진행 시제를 이루는 동사(V)',
    'O(명사절)' => '동사의 목적어 역할을 하는 명사절이므로 목적어·보어(O/C)',
    'O(준동사)' => '동사의 목적어 역할을 하는 준동사구이므로 목적어·보어(O/C)',
    'C(준동사)' => '주어·동사를 보충 설명하는 준동사 보어이므로 목적어·보어(O/C)',
    '간접목적어' => '행위의 대상을 나타내는 간접목적어(O/C)',
    _ => switch (bucket) {
      ChunkHighlightBucket.subject => '문장의 주체가 되는 주어(S)',
      ChunkHighlightBucket.verb => '문장의 핵심 서술어인 동사(V)',
      ChunkHighlightBucket.objectComplement => '동사의 대상이나 보충어인 목적어·보어(O/C)',
      ChunkHighlightBucket.modifier => '문장의 핵심 성분을 꾸며 주는 (수식어구)',
    },
  };
}
