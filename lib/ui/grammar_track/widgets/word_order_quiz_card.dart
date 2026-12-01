import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// Track 2 어순 배열 퀴즈 카드 위젯입니다.
///
/// 섞여 있는 토큰 칩을 순서대로 탭해 영어 문장을 완성하고 정답 여부를 확인합니다.
final class WordOrderQuizCard extends StatelessWidget {
  /// [WordOrderQuizCard] 인스턴스를 생성합니다.
  const WordOrderQuizCard({
    super.key,
    required this.shuffledTokens,
    required this.selectedTokenIndices,
    required this.feedback,
    required this.canSubmit,
    required this.onToggleToken,
    required this.onReset,
    required this.onSubmit,
  });

  /// 섞어 둔 퀴즈 토큰 목록.
  final List<String> shuffledTokens;

  /// 사용자가 순서대로 선택한 토큰 인덱스 목록.
  final List<int> selectedTokenIndices;

  /// 현재 퀴즈 정답 판정 상태.
  final QuizFeedback feedback;

  /// 모든 토큰이 선택되어 제출 가능한지 여부.
  final bool canSubmit;

  /// 토큰 칩 탭 콜백.
  final ValueChanged<int> onToggleToken;

  /// 선택 초기화 콜백.
  final VoidCallback onReset;

  /// 정답 확인 콜백.
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final learningTheme = theme.extension<LearningSemanticTheme>()!;

    final assembledSentence = selectedTokenIndices
        .map((tokenIndex) => shuffledTokens[tokenIndex])
        .join(' ');

    return Card(
      child: Padding(
        padding: AppDimensions.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('어순 배열 퀴즈', style: textTheme.titleSmall),
                TextButton(
                  onPressed: selectedTokenIndices.isEmpty ? null : onReset,
                  child: const Text('초기화'),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Container(
              constraints: const BoxConstraints(
                minHeight: AppDimensions.minTouchTargetSize,
              ),
              padding: AppDimensions.cardPadding,
              decoration: BoxDecoration(
                color: colorScheme.surfaceContainerHighest,
                borderRadius: AppDimensions.borderRadiusMedium,
              ),
              child: Text(
                assembledSentence.isEmpty
                    ? '아래 조각을 순서대로 탭해 문장을 완성하세요'
                    : assembledSentence,
                style: assembledSentence.isEmpty
                    ? textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      )
                    : textTheme.bodyLarge,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Wrap(
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                for (var index = 0; index < shuffledTokens.length; index++)
                  ChoiceChip(
                    label: Text(shuffledTokens[index]),
                    selected: selectedTokenIndices.contains(index),
                    onSelected: (_) => onToggleToken(index),
                  ),
              ],
            ),
            if (feedback != QuizFeedback.pending) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingMedium),
              Container(
                padding: AppDimensions.cardPadding,
                decoration: BoxDecoration(
                  color: feedback == QuizFeedback.correct
                      ? learningTheme.correctContainer
                      : learningTheme.incorrectContainer,
                  borderRadius: AppDimensions.borderRadiusMedium,
                ),
                child: Text(
                  feedback == QuizFeedback.correct
                      ? '정답입니다! 문장 구조를 정확히 배열했습니다.'
                      : '어순이 일치하지 않습니다. 끊어 읽기 구조를 확인하고 다시 시도해 보세요.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: feedback == QuizFeedback.correct
                        ? learningTheme.correctForeground
                        : learningTheme.incorrectForeground,
                  ),
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingMedium),
            FilledButton(
              onPressed: canSubmit ? onSubmit : null,
              child: const Text('정답 확인'),
            ),
          ],
        ),
      ),
    );
  }
}
