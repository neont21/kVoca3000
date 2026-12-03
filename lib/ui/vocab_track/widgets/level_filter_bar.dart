import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:material_ui/material_ui.dart';

/// 교육부 권장 3단계 어휘 수준([WordLevel]), 오답 복습, 확실한 단어 숨기기 옵션을
/// 1줄 요약 바와 바텀시트 선택기로 제공하는 컴팩트 필터 바입니다.
///
/// 좁은 폴더블 커버 화면(iPhone Duo 등)에서도 상단 영역을 최소화하여
/// 플래시카드와 4지선다 퀴즈 카드의 세로 가시 영역을 최대한 확보합니다.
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

  /// 오답 복습 필터 토글 시 호출할 콜백.
  final VoidCallback? onToggleWrongOnly;

  /// 확실히 아는 단어(`확실함`/`쉬움`)를 향후 학습에서 숨기는 옵션 활성화 여부.
  final bool hideMasteredWords;

  /// 선택 수준 내 제외된(`isExcluded == true`) 단어 수.
  final int excludedWordCount;

  /// 확실한 단어 숨기기 토글 시 호출할 콜백.
  final VoidCallback? onToggleHideMastered;

  bool get _isAllLevelsSelected =>
      selectedLevels.length == WordLevel.values.length;

  bool get _hasActiveFilter =>
      !_isAllLevelsSelected || onlyWrongWords || hideMasteredWords;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            _buildSummaryLabel(),
            style: textTheme.labelLarge?.copyWith(
              color: _hasActiveFilter
                  ? colorScheme.primary
                  : colorScheme.onSurfaceVariant,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        const SizedBox(width: AppDimensions.spacingSmall),
        OutlinedButton.icon(
          onPressed: () => _openFilterSheet(context),
          icon: const Icon(Icons.tune_rounded, size: 18),
          label: const Text('학습 필터'),
        ),
      ],
    );
  }

  String _buildSummaryLabel() {
    final segments = <String>[];
    if (_isAllLevelsSelected) {
      segments.add('전체 어휘');
    } else {
      final orderedLabels = WordLevel.values
          .where(selectedLevels.contains)
          .map((level) => level.displayLabel)
          .join(' · ');
      segments.add(orderedLabels);
    }
    if (onlyWrongWords) {
      segments.add(wrongWordCount > 0 ? '오답 $wrongWordCount' : '오답 복습');
    }
    if (hideMasteredWords) {
      segments.add(
        excludedWordCount > 0 ? '확실함 숨김 ($excludedWordCount)' : '확실함 숨김',
      );
    }
    return segments.join(' · ');
  }

  void _openFilterSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      useSafeArea: true,
      isScrollControlled: true,
      showDragHandle: true,
      constraints: const BoxConstraints(
        maxWidth: AdaptiveBreakpoints.bottomSheetMaxWidth,
      ),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusExtraLarge),
        ),
      ),
      builder: (sheetContext) => _VocabFilterBottomSheet(
        initialSelectedLevels: selectedLevels,
        isLevelFilterLocked: isLevelFilterLocked,
        initialOnlyWrongWords: onlyWrongWords,
        wrongWordCount: wrongWordCount,
        initialHideMasteredWords: hideMasteredWords,
        excludedWordCount: excludedWordCount,
        onToggleLevel: onToggle,
        onToggleWrongOnly: onToggleWrongOnly,
        onToggleHideMastered: onToggleHideMastered,
      ),
    );
  }
}

final class _VocabFilterBottomSheet extends StatefulWidget {
  const _VocabFilterBottomSheet({
    required this.initialSelectedLevels,
    required this.isLevelFilterLocked,
    required this.initialOnlyWrongWords,
    required this.wrongWordCount,
    required this.initialHideMasteredWords,
    required this.excludedWordCount,
    required this.onToggleLevel,
    required this.onToggleWrongOnly,
    required this.onToggleHideMastered,
  });

  final Set<WordLevel> initialSelectedLevels;
  final bool isLevelFilterLocked;
  final bool initialOnlyWrongWords;
  final int wrongWordCount;
  final bool initialHideMasteredWords;
  final int excludedWordCount;
  final ValueChanged<WordLevel> onToggleLevel;
  final VoidCallback? onToggleWrongOnly;
  final VoidCallback? onToggleHideMastered;

  @override
  State<_VocabFilterBottomSheet> createState() =>
      _VocabFilterBottomSheetState();
}

final class _VocabFilterBottomSheetState
    extends State<_VocabFilterBottomSheet> {
  late Set<WordLevel> _selectedLevels;
  late bool _onlyWrongWords;
  late bool _hideMasteredWords;

  @override
  void initState() {
    super.initState();
    _selectedLevels = Set<WordLevel>.of(widget.initialSelectedLevels);
    _onlyWrongWords = widget.initialOnlyWrongWords;
    _hideMasteredWords = widget.initialHideMasteredWords;
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingExtraLarge,
          0,
          AppDimensions.spacingExtraLarge,
          AppDimensions.spacingExtraLarge,
        ),
        child: SizedBox(
          width: double.infinity,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Semantics(
              header: true,
              child: Text('단어 학습 필터', style: textTheme.titleMedium),
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Text(
              '어휘 수준',
              style: textTheme.labelLarge?.copyWith(
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            Wrap(
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                for (final level in WordLevel.values)
                  FilterChip(
                    selected: _selectedLevels.contains(level),
                    label: Text(level.displayLabel),
                    onSelected: widget.isLevelFilterLocked
                        ? null
                        : (_) {
                            if (_selectedLevels.length == 1 &&
                                _selectedLevels.contains(level)) {
                              return;
                            }
                            setState(() {
                              if (!_selectedLevels.remove(level)) {
                                _selectedLevels.add(level);
                              }
                            });
                            widget.onToggleLevel(level);
                          },
                  ),
              ],
            ),
            if (widget.isLevelFilterLocked) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingExtraSmall),
              Text(
                '세션 진행 중에는 어휘 수준을 변경할 수 없습니다.',
                style: textTheme.bodySmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingMedium),
            const Divider(),
            if (widget.onToggleWrongOnly != null)
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _onlyWrongWords,
                onChanged: (_) {
                  setState(() {
                    _onlyWrongWords = !_onlyWrongWords;
                  });
                  widget.onToggleWrongOnly!();
                },
                title: Text(
                  widget.wrongWordCount > 0
                      ? '오답 복습 (${widget.wrongWordCount})'
                      : '오답 복습',
                ),
                subtitle: const Text('틀린 기록이 있는 단어만 집중 학습합니다.'),
              ),
            if (widget.onToggleHideMastered != null)
              SwitchListTile.adaptive(
                contentPadding: EdgeInsets.zero,
                value: _hideMasteredWords,
                onChanged: (_) {
                  setState(() {
                    _hideMasteredWords = !_hideMasteredWords;
                  });
                  widget.onToggleHideMastered!();
                },
                title: Text(
                  widget.excludedWordCount > 0
                      ? '확실한 단어 숨기기 (${widget.excludedWordCount})'
                      : '확실한 단어 숨기기',
                ),
                subtitle: const Text('확실함으로 평가한 단어를 이후 세션에서 제외합니다.'),
              ),
          ],
          ),
        ),
      ),
    );
  }
}
