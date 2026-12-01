import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:material_ui/material_ui.dart';

/// 단어의 권장 학교급([WordLevel])을 디자인 시스템 시맨틱 색상으로 표시하는 배지 위젯입니다.
final class LevelBadge extends StatelessWidget {
  /// 표시할 [level]로 [LevelBadge]를 생성합니다.
  const LevelBadge({super.key, required this.level});

  /// 교육과정 권장 수준.
  final WordLevel level;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learningTheme = theme.extension<LearningSemanticTheme>()!;

    final (foregroundColor, backgroundColor) = switch (level) {
      WordLevel.elementary => (
        learningTheme.elementaryBadgeForeground,
        learningTheme.elementaryBadgeContainer,
      ),
      WordLevel.common => (
        learningTheme.commonBadgeForeground,
        learningTheme.commonBadgeContainer,
      ),
      WordLevel.highSchool => (
        learningTheme.highSchoolBadgeForeground,
        learningTheme.highSchoolBadgeContainer,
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
        level.displayLabel,
        style: theme.textTheme.labelMedium?.copyWith(color: foregroundColor),
      ),
    );
  }
}
