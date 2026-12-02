import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// 단어의 현재 이해도 단계([WordMasteryStatus])를 시맨틱 색상 배지로 표시하는 위젯입니다.
final class MasteryStatusBadge extends StatelessWidget {
  /// [MasteryStatusBadge] 인스턴스를 생성합니다.
  const MasteryStatusBadge({super.key, required this.status});

  /// 표시할 이해도 상태.
  final WordMasteryStatus status;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>()!;

    final (Color backgroundColor, Color foregroundColor) = switch (status) {
      WordMasteryStatus.unstudied => (
        colorScheme.surfaceContainerHighest,
        colorScheme.onSurfaceVariant,
      ),
      WordMasteryStatus.wrong => (
        semanticTheme.ratingAgainContainer,
        semanticTheme.ratingAgainForeground,
      ),
      WordMasteryStatus.learning => (
        semanticTheme.ratingGoodContainer,
        semanticTheme.ratingGoodForeground,
      ),
      WordMasteryStatus.mastered => (
        semanticTheme.ratingEasyContainer,
        semanticTheme.ratingEasyForeground,
      ),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSmall,
        vertical: AppDimensions.spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDimensions.borderRadiusSmall,
      ),
      child: Text(
        status.displayLabel,
        style: theme.textTheme.labelSmall?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
