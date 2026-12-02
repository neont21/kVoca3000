import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 교육부 권장 3단계 어휘 수준([WordLevel]), 오답 복습, 확실한 단어 숨기기 필터를 제공하는 칩 바입니다.
final class LevelFilterBar extends StatelessWidget {
  /// [LevelFilterBar] 인스턴스를 생성합니다.
  const LevelFilterBar({
    super.key,
    required this.selectedLevels,
    required this.onToggle,
    this.isLevelFilterLocked = false,
    this.onlyWrongWords = false,
    this.wrongWordCount = 0,
    this.onToggleWrongOnly,
    this.hideMasteredWords = false,
    this.excludedWordCount = 0,
    this.onToggleHideMastered,
  });

  /// 현재 선택된 수준 집합.
  final Set<WordLevel> selectedLevels;

  /// 특정 수준 칩을 탭했을 때 호출할 콜백.
  final ValueChanged<WordLevel> onToggle;

  /// 학습 세션 진행 중 단어 수준 필터 칩을 비활성화할지 여부.
  final bool isLevelFilterLocked;

  /// 미해결 오답 단어만 모아 보는 필터 활성화 여부.
  final bool onlyWrongWords;

  /// 선택 수준 내 미해결 오답 단어 수.
  final int wrongWordCount;

  /// 오답 복습 필터 칩 탭 시 호출할 콜백.
  final VoidCallback? onToggleWrongOnly;

  /// 확실히 아는 단어(`확실함`/`쉬움`)를 향후 학습에서 숨기는 옵션 활성화 여부.
  final bool hideMasteredWords;

  /// 선택 수준 내 제외된(`isExcluded == true`) 단어 수.
  final int excludedWordCount;

  /// 확실한 단어 숨기기 칩 탭 시 호출할 콜백.
  final VoidCallback? onToggleHideMastered;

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
            onSelected: isLevelFilterLocked ? null : (_) => onToggle(level),
          ),
        if (onToggleWrongOnly != null)
          FilterChip(
            selected: onlyWrongWords,
            label: Text(
              wrongWordCount > 0 ? '오답 복습 ($wrongWordCount)' : '오답 복습',
            ),
            onSelected: (_) => onToggleWrongOnly!(),
          ),
        if (onToggleHideMastered != null)
          FilterChip(
            selected: hideMasteredWords,
            label: Text(
              excludedWordCount > 0
                  ? '확실한 단어 숨기기 ($excludedWordCount)'
                  : '확실한 단어 숨기기',
            ),
            onSelected: (_) => onToggleHideMastered!(),
          ),
      ],
    );
  }
}
