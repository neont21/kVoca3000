import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 원격 정적 학습 번들이 갱신되었을 때 홈 대시보드 상단에 표시하는 닫기 가능한 안내 배너입니다.
///
/// 예: `"구문·문법 학습 예문이 20개 추가되었습니다."`, `"일부 예문의 오탈자가 수정되었습니다."`
final class ContentUpdateNoticeBanner extends StatelessWidget {
  /// 안내 문구 [message]와 닫기 콜백 [onDismiss]으로 [ContentUpdateNoticeBanner]를 생성합니다.
  const ContentUpdateNoticeBanner({
    super.key,
    required this.message,
    required this.onDismiss,
  });

  /// 사용자에게 표시할 콘텐츠 업데이트 안내 문구.
  final String message;

  /// 닫기 버튼 탭 시 호출할 콜백.
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;

    return Semantics(
      container: true,
      liveRegion: true,
      child: Material(
        color: colorScheme.secondaryContainer,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLarge,
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidthThin,
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spacingLarge,
            AppDimensions.spacingSmall,
            AppDimensions.spacingExtraSmall,
            AppDimensions.spacingSmall,
          ),
          child: Row(
            children: <Widget>[
              Icon(
                Icons.campaign_outlined,
                color: colorScheme.onSecondaryContainer,
              ),
              const SizedBox(width: AppDimensions.spacingMedium),
              Expanded(
                child: Text(
                  message,
                  style: textTheme.bodyMedium?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
              IconButton(
                onPressed: onDismiss,
                tooltip: '업데이트 안내 닫기',
                icon: Icon(
                  Icons.close_rounded,
                  color: colorScheme.onSecondaryContainer,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
