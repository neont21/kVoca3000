import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 홈 대시보드에서 Track 1 또는 Track 2 학습 세션으로 진입하는 CTA 카드 위젯입니다.
final class TrackLauncherCard extends StatelessWidget {
  /// [TrackLauncherCard] 인스턴스를 생성합니다.
  const TrackLauncherCard({
    super.key,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.badgeLabel,
    required this.onTap,
  });

  /// 트랙을 대표하는 아이콘.
  final IconData icon;

  /// 카드 제목 (예: `Track 1 · 단어 학습`).
  final String title;

  /// 트랙 설명 문구.
  final String subtitle;

  /// 우측 상단에 표시할 핵심 지표 배지 (예: `복습 12개`).
  final String badgeLabel;

  /// 카드 탭 시 실행할 라우팅 콜백.
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: AppDimensions.cardPadding,
          child: Row(
            children: <Widget>[
              Container(
                width: AppDimensions.minTouchTargetSize,
                height: AppDimensions.minTouchTargetSize,
                decoration: BoxDecoration(
                  color: colorScheme.primaryContainer,
                  borderRadius: AppDimensions.borderRadiusMedium,
                ),
                child: Icon(icon, color: colorScheme.onPrimaryContainer),
              ),
              const SizedBox(width: AppDimensions.spacingLarge),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(title, style: textTheme.titleSmall),
                    const SizedBox(height: AppDimensions.spacingExtraSmall),
                    Text(
                      subtitle,
                      style: textTheme.bodySmall?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSmall),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spacingSmall,
                  vertical: AppDimensions.spacingExtraSmall,
                ),
                decoration: BoxDecoration(
                  color: colorScheme.secondaryContainer,
                  borderRadius: AppDimensions.borderRadiusSmall,
                ),
                child: Text(
                  badgeLabel,
                  style: textTheme.labelMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
