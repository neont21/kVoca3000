import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 교육부 권장 3단계 어휘 수준([WordLevel])을 다중 선택하는 필터 칩 바입니다.
final class LevelFilterBar extends StatelessWidget {
  /// [LevelFilterBar] 인스턴스를 생성합니다.
  const LevelFilterBar({
    super.key,
    required this.selectedLevels,
    required this.onToggle,
  });

  /// 현재 선택된 수준 집합.
  final Set<WordLevel> selectedLevels;

  /// 특정 수준 칩을 탭했을 때 호출할 콜백.
  final ValueChanged<WordLevel> onToggle;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppDimensions.spacingSmall,
      runSpacing: AppDimensions.spacingSmall,
      children: <Widget>[
        for (final level in WordLevel.values)
          FilterChip(
            selected: selectedLevels.contains(level),
            label: Text(level.displayLabel),
            onSelected: (_) => onToggle(level),
          ),
      ],
    );
  }
}
