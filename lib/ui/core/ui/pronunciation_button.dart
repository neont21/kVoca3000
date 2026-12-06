import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 영어 표제어 또는 예문 발음을 온디바이스 TTS로 재생하는 공용 스피커 버튼입니다.
///
/// WCAG 2.1 AA 최소 터치 타깃(48×48dp)과 스크린 리더 시맨틱 라벨을 준수합니다.
final class PronunciationButton extends StatelessWidget {
  /// [PronunciationButton] 인스턴스를 생성합니다.
  const PronunciationButton({
    super.key,
    required this.onPressed,
    this.semanticLabel = '영어 발음 듣기',
    this.iconSize,
  });

  /// 발음 재생 버튼 탭 시 실행할 콜백.
  final VoidCallback onPressed;

  /// 툴팁 및 스크린 리더 안내 문구.
  final String semanticLabel;

  /// 스피커 아이콘 크기 (`null`이면 Material 기본 아이콘 크기를 따릅니다).
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return IconButton(
      onPressed: onPressed,
      tooltip: semanticLabel,
      constraints: const BoxConstraints(
        minWidth: AppDimensions.minTouchTargetSize,
        minHeight: AppDimensions.minTouchTargetSize,
      ),
      icon: Icon(
        Icons.volume_up_rounded,
        size: iconSize,
        color: colorScheme.primary,
        semanticLabel: semanticLabel,
      ),
    );
  }
}
