import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 단어·구문 카드 및 상세 시트에서 북마크 상태를 1탭으로 전환하는 공용 버튼입니다.
final class BookmarkToggleButton extends StatelessWidget {
  /// [BookmarkToggleButton] 인스턴스를 생성합니다.
  const BookmarkToggleButton({
    super.key,
    required this.isBookmarked,
    required this.onPressed,
  });

  /// 현재 북마크 활성화 여부.
  final bool isBookmarked;

  /// 탭 시 호출할 토글 콜백.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final tooltipText = isBookmarked ? '북마크 해제' : '북마크 저장';

    return IconButton(
      tooltip: tooltipText,
      isSelected: isBookmarked,
      onPressed: onPressed,
      icon: Icon(
        Icons.bookmark_border_rounded,
        color: colorScheme.onSurfaceVariant,
      ),
      selectedIcon: Icon(
        Icons.bookmark_rounded,
        color: colorScheme.primary,
      ),
    );
  }
}

/// 각 최상위 탭 `AppBar` 우측 카드 정렬선(16pt)에 맞춰 배치하는 `32pt` 원형 액션 버튼입니다.
///
/// 홈(계정)·단어 학습(단어 북마크)·구문·문법(구문 북마크) 탭 간 동일한 시각적 규격을 유지합니다.
final class CompactAppBarActionButton extends StatelessWidget {
  /// [CompactAppBarActionButton] 인스턴스를 생성합니다.
  const CompactAppBarActionButton({
    super.key,
    required this.icon,
    required this.tooltip,
    required this.onPressed,
    this.isHighlighted = false,
  });

  /// 버튼 중앙에 표시할 아이콘.
  final IconData icon;

  /// 접근성 라벨 및 툴팁 문구.
  final String tooltip;

  /// 탭 시 호출할 콜백.
  final VoidCallback onPressed;

  /// 활성 강조 톤(`primaryContainer`) 적용 여부.
  final bool isHighlighted;

  static const double _iconSize = 18;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Padding(
      // 48pt 터치 영역 내 중앙 배치된 32pt 원의 우측 여백(8pt) + 외부 8pt = 16pt
      padding: const EdgeInsets.only(right: AppDimensions.spacingSmall),
      child: Tooltip(
        message: tooltip,
        excludeFromSemantics: true,
        child: Semantics(
          button: true,
          label: tooltip,
          child: InkResponse(
            onTap: onPressed,
            radius: AppDimensions.radiusExtraLarge,
            child: SizedBox(
              width: AppDimensions.minTouchTargetSize,
              height: AppDimensions.minTouchTargetSize,
              child: Center(
                child: Container(
                  width: AppDimensions.spacingDoubleExtraLarge,
                  height: AppDimensions.spacingDoubleExtraLarge,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: isHighlighted
                        ? colorScheme.primaryContainer
                        : colorScheme.surfaceContainerLow,
                    border: isHighlighted
                        ? null
                        : Border.all(
                            color: colorScheme.outlineVariant,
                            width: AppDimensions.borderWidthThin,
                          ),
                  ),
                  child: Icon(
                    icon,
                    size: _iconSize,
                    color: isHighlighted
                        ? colorScheme.onPrimaryContainer
                        : colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
