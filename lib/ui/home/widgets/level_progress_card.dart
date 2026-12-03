import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/level_badge.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// 단일 어휘 수준의 학습 진도율과 진행 바를 표시하는 카드 위젯입니다.
final class LevelProgressCard extends StatelessWidget {
  /// 표시할 [summary]와 선택적 탭 콜백 [onTap]으로 [LevelProgressCard]를 생성합니다.
  const LevelProgressCard({super.key, required this.summary, this.onTap});

  /// 해당 수준의 학습 진도 요약.
  final LevelProgressSummary summary;

  /// 카드 탭 시 해당 수준 어휘 목록으로 이동할 때 호출하는 콜백.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final percentage = (summary.progressRatio * 100).round();

    return Semantics(
      button: onTap != null,
      label:
          '${summary.level.displayLabel}, 전체 ${summary.totalWords}개 중 ${summary.studiedWords}개 학습, $percentage%',
      excludeSemantics: true,
      child: Card(
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: AppDimensions.cardPadding,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    LevelBadge(level: summary.level),
                    const Spacer(),
                    Text(
                      '${summary.studiedWords} / ${summary.totalWords} ($percentage%)',
                      style: textTheme.labelMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                    if (onTap != null) ...<Widget>[
                      const SizedBox(width: AppDimensions.spacingExtraSmall),
                      Icon(
                        Icons.chevron_right_rounded,
                        size: 18,
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: AppDimensions.spacingMedium),
                LinearProgressIndicator(value: summary.progressRatio),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
