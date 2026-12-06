import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/themes/syntax_highlight_theme.dart';
import 'package:k_voca_3000/ui/core/ui/pronunciation_button.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/chunk_mistake_explainer.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunked_sentence_view.dart';
import 'package:material_ui/material_ui.dart';

/// Track 2 단어 단위 다중 선택 끊어 읽기 하이라이트 퀴즈 카드 위젯입니다.
///
/// 사용자가 상단 역할 팔레트(`주어(S)`, `동사(V)`, `목적어·보어(O/C)`, `(수식어구)`)에서
/// 브러시를 선택한 뒤 문장의 개별 단어를 직접 탭해 다중 선택으로 색칠하고 채점합니다.
/// 오답 제출 시 틀린 모든 구문 청크별 오답 이유와 정답 구문 분석을 함께 제공합니다.
final class ChunkHighlightQuizCard extends StatelessWidget {
  /// [ChunkHighlightQuizCard] 인스턴스를 생성합니다.
  const ChunkHighlightQuizCard({
    super.key,
    required this.sentence,
    required this.wordTokens,
    required this.activeBrush,
    required this.assignedBuckets,
    required this.feedback,
    required this.mistakeExplanations,
    required this.canSubmit,
    required this.onSelectBrush,
    required this.onToggleWord,
    required this.onReset,
    required this.onSubmit,
    this.onSpeakText,
  });

  /// 현재 출제 중인 구문 문장.
  final GrammarSentence sentence;

  /// 문장을 공백 기준 개별 단어로 분해한 퀴즈 토큰 목록.
  final List<QuizWordToken> wordTokens;

  /// 현재 선택된 역할 브러시.
  final ChunkHighlightBucket activeBrush;

  /// 사용자가 각 단어 인덱스에 지정한 역할 매핑.
  final Map<int, ChunkHighlightBucket> assignedBuckets;

  /// 채점 피드백 상태.
  final QuizFeedback feedback;

  /// 오답 제출 시 표시할 청크 단위 오답 이유 목록.
  final List<ChunkMistakeExplanation> mistakeExplanations;

  /// 정답 제출 가능 여부.
  final bool canSubmit;

  /// 역할 브러시 변경 콜백.
  final ValueChanged<ChunkHighlightBucket> onSelectBrush;

  /// 개별 단어 탭 콜백.
  final ValueChanged<int> onToggleWord;

  /// 칠하기 초기화 콜백.
  final VoidCallback onReset;

  /// 정답 확인 제출 콜백.
  final VoidCallback onSubmit;

  /// 구문 문장 발음 재생 콜백 (`null`이면 TTS 미지원으로 간주해 버튼을 숨깁니다).
  final ValueChanged<String>? onSpeakText;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final syntaxTheme = theme.extension<SyntaxHighlightTheme>()!;
    final learningTheme = theme.extension<LearningSemanticTheme>()!;
    final isSubmitted = feedback != QuizFeedback.pending;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.spacingLarge),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Expanded(
                  child: Text(
                    '역할을 고른 뒤 해당하는 단어를 모두 탭하세요',
                    style: textTheme.titleSmall,
                  ),
                ),
                if (onSpeakText != null)
                  PronunciationButton(
                    onPressed: () => onSpeakText!(sentence.englishText),
                    semanticLabel: '구문 문장 발음 듣기',
                  ),
                TextButton(
                  onPressed: assignedBuckets.isEmpty ? null : onReset,
                  child: const Text('초기화'),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Wrap(
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                for (final bucket in ChunkHighlightBucket.values)
                  _BrushPaletteChip(
                    bucket: bucket,
                    isSelected: activeBrush == bucket,
                    syntaxTheme: syntaxTheme,
                    onTap: () => onSelectBrush(bucket),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Wrap(
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                for (final token in wordTokens)
                  _TappableWordChip(
                    token: token,
                    assignedBucket: assignedBuckets[token.index],
                    showValidation: isSubmitted,
                    syntaxTheme: syntaxTheme,
                    learningTheme: learningTheme,
                    onTap: feedback == QuizFeedback.correct
                        ? null
                        : () => onToggleWord(token.index),
                  ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            if (isSubmitted) ...<Widget>[
              _QuizResultBanner(
                isCorrect: feedback == QuizFeedback.correct,
                learningTheme: learningTheme,
              ),
              if (feedback == QuizFeedback.incorrect &&
                  mistakeExplanations.isNotEmpty) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingMedium),
                Text(
                  '오답 이유 해설',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSmall),
                for (final explanation in mistakeExplanations) ...<Widget>[
                  _MistakeExplanationRow(
                    explanation: explanation,
                    syntaxTheme: syntaxTheme,
                  ),
                  const SizedBox(height: AppDimensions.spacingSmall),
                ],
              ],
              if (feedback == QuizFeedback.incorrect) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSmall),
                Text(
                  '정답 구문 분석',
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                const SizedBox(height: AppDimensions.spacingSmall),
                ChunkedSentenceView(sentence: sentence, showChunking: true),
                const SizedBox(height: AppDimensions.spacingMedium),
              ] else
                const SizedBox(height: AppDimensions.spacingMedium),
              const Divider(),
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(sentence.koreanTranslation, style: textTheme.bodyLarge),
            ] else
              FilledButton(
                onPressed: canSubmit ? onSubmit : null,
                child: Text(
                  canSubmit
                      ? '정답 확인 (${assignedBuckets.length}/${wordTokens.length}단어 표시)'
                      : '단어를 탭해 구문 역할을 칠해 주세요',
                ),
              ),
          ],
        ),
      ),
    );
  }
}

final class _MistakeExplanationRow extends StatelessWidget {
  const _MistakeExplanationRow({
    required this.explanation,
    required this.syntaxTheme,
  });

  final ChunkMistakeExplanation explanation;
  final SyntaxHighlightTheme syntaxTheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final (foreground, background) = _colorsForBucket(
      syntaxTheme,
      explanation.expectedBucket,
    );

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spacingSmall,
            vertical: AppDimensions.spacingExtraSmall,
          ),
          decoration: BoxDecoration(
            color: background,
            borderRadius: AppDimensions.borderRadiusSmall,
          ),
          child: Text(
            explanation.expectedBucket.displayLabel,
            style: textTheme.labelSmall?.copyWith(color: foreground),
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSmall),
        Expanded(
          child: Text(explanation.message, style: textTheme.bodySmall),
        ),
      ],
    );
  }
}

final class _BrushPaletteChip extends StatelessWidget {
  const _BrushPaletteChip({
    required this.bucket,
    required this.isSelected,
    required this.syntaxTheme,
    required this.onTap,
  });

  final ChunkHighlightBucket bucket;
  final bool isSelected;
  final SyntaxHighlightTheme syntaxTheme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (foreground, background) = _colorsForBucket(syntaxTheme, bucket);
    final textTheme = Theme.of(context).textTheme;

    return Semantics(
      button: true,
      selected: isSelected,
      label: '${bucket.displayLabel} 브러시',
      excludeSemantics: true,
      child: Material(
        color: background,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
          side: BorderSide(
            color: isSelected ? foreground : background,
            width: isSelected ? 2 : 1,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppDimensions.minTouchTargetSize,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMedium,
                vertical: AppDimensions.spacingSmall,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  if (isSelected) ...<Widget>[
                    Icon(Icons.check_rounded, size: 16, color: foreground),
                    const SizedBox(width: AppDimensions.spacingExtraSmall),
                  ],
                  Text(
                    bucket.displayLabel,
                    style: textTheme.labelMedium?.copyWith(color: foreground),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _TappableWordChip extends StatelessWidget {
  const _TappableWordChip({
    required this.token,
    required this.assignedBucket,
    required this.showValidation,
    required this.syntaxTheme,
    required this.learningTheme,
    required this.onTap,
  });

  final QuizWordToken token;
  final ChunkHighlightBucket? assignedBucket;
  final bool showValidation;
  final SyntaxHighlightTheme syntaxTheme;
  final LearningSemanticTheme learningTheme;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final isTokenCorrect = assignedBucket == token.expectedBucket;

    final Color backgroundColor;
    final Color foregroundColor;
    final Color borderColor;

    if (assignedBucket != null) {
      final (bucketFg, bucketBg) = _colorsForBucket(
        syntaxTheme,
        assignedBucket!,
      );
      foregroundColor = bucketFg;
      backgroundColor = bucketBg;
      borderColor = showValidation
          ? (isTokenCorrect
                ? learningTheme.correctForeground
                : learningTheme.incorrectForeground)
          : bucketFg;
    } else {
      backgroundColor = colorScheme.surfaceContainerLow;
      foregroundColor = colorScheme.onSurface;
      borderColor = showValidation && token.expectedBucket != null
          ? learningTheme.incorrectForeground
          : colorScheme.outlineVariant;
    }

    final roleText = assignedBucket?.displayLabel ?? '미지정';
    final hasValidationMark =
        showValidation &&
        (assignedBucket != null || token.expectedBucket != null);
    final semanticValue = hasValidationMark
        ? '$roleText, ${isTokenCorrect ? '정답' : '오답'}'
        : roleText;

    return Semantics(
      button: true,
      enabled: onTap != null,
      label: token.text,
      value: semanticValue,
      excludeSemantics: true,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppDimensions.radiusSmall),
          side: BorderSide(color: borderColor, width: showValidation ? 2 : 1),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minWidth: AppDimensions.minTouchTargetSize,
              minHeight: AppDimensions.minTouchTargetSize,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMedium,
                vertical: AppDimensions.spacingSmall,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Text(
                    token.text,
                    style: textTheme.bodyLarge?.copyWith(
                      color: foregroundColor,
                      fontWeight: assignedBucket != null
                          ? FontWeight.w600
                          : FontWeight.w400,
                    ),
                  ),
                  if (hasValidationMark) ...<Widget>[
                    const SizedBox(width: AppDimensions.spacingExtraSmall),
                    Icon(
                      isTokenCorrect
                          ? Icons.check_circle_outline_rounded
                          : Icons.highlight_off_rounded,
                      size: 14,
                      color: isTokenCorrect
                          ? learningTheme.correctForeground
                          : learningTheme.incorrectForeground,
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

final class _QuizResultBanner extends StatelessWidget {
  const _QuizResultBanner({
    required this.isCorrect,
    required this.learningTheme,
  });

  final bool isCorrect;
  final LearningSemanticTheme learningTheme;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final background = isCorrect
        ? learningTheme.correctContainer
        : learningTheme.incorrectContainer;
    final foreground = isCorrect
        ? learningTheme.correctForeground
        : learningTheme.incorrectForeground;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(AppDimensions.spacingMedium),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMedium),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              isCorrect
                  ? Icons.check_circle_rounded
                  : Icons.error_outline_rounded,
              color: foreground,
            ),
            const SizedBox(width: AppDimensions.spacingSmall),
            Expanded(
              child: Text(
                isCorrect
                    ? '정답입니다! 문장의 핵심 구조를 정확히 파악했습니다.'
                    : '일부 단어의 구문 역할이 다릅니다. 아래 오답 해설을 확인해 보세요.',
                style: textTheme.labelLarge?.copyWith(color: foreground),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

(Color, Color) _colorsForBucket(
  SyntaxHighlightTheme theme,
  ChunkHighlightBucket bucket,
) {
  return switch (bucket) {
    ChunkHighlightBucket.subject => (
      theme.subjectForeground,
      theme.subjectContainer,
    ),
    ChunkHighlightBucket.verb => (theme.verbForeground, theme.verbContainer),
    ChunkHighlightBucket.objectComplement => (
      theme.objectComplementForeground,
      theme.objectComplementContainer,
    ),
    ChunkHighlightBucket.modifier => (
      theme.modifierForeground,
      theme.modifierContainer,
    ),
  };
}
