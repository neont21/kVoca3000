import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// 고교 핵심 문법 8대 카테고리 필터 요약 바 및 바텀시트 선택기 위젯입니다.
///
/// 기본 상태는 8대 카테고리 전체 선택이며, 바텀시트에서 `전체 선택` / `선택 해제` 및
/// 개별 칩 토글 후 `적용`을 누를 때 한 번에 필터를 반영합니다.
final class GrammarCategoryFilterBar extends StatelessWidget {
  /// [GrammarCategoryFilterBar] 인스턴스를 생성합니다.
  const GrammarCategoryFilterBar({
    super.key,
    required this.selectedCategories,
    required this.onApply,
    required this.onSelectAll,
  });

  /// 현재 적용된 문법 카테고리 집합 (기본값: 8대 카테고리 전체).
  final Set<GrammarCategory> selectedCategories;

  /// 바텀시트에서 `적용`을 눌렀을 때 선택된 카테고리 집합을 전달하는 콜백.
  final ValueChanged<Set<GrammarCategory>> onApply;

  /// 상단 요약 바에서 전체 8대 카테고리로 되돌릴 때 호출하는 콜백.
  final VoidCallback onSelectAll;

  bool get _isAllSelected =>
      selectedCategories.length == GrammarCategory.values.length;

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
              color: _isAllSelected
                  ? colorScheme.onSurfaceVariant
                  : colorScheme.primary,
            ),
            overflow: TextOverflow.ellipsis,
          ),
        ),
        if (!_isAllSelected)
          TextButton(
            onPressed: onSelectAll,
            child: const Text('전체 선택'),
          ),
        const SizedBox(width: AppDimensions.spacingExtraSmall),
        OutlinedButton.icon(
          onPressed: () => _openFilterSheet(context),
          icon: const Icon(Icons.tune_rounded),
          label: Text(
            _isAllSelected
                ? '문법 필터'
                : '문법 필터 (${selectedCategories.length}/${GrammarCategory.values.length})',
          ),
        ),
      ],
    );
  }

  String _buildSummaryLabel() {
    if (_isAllSelected || selectedCategories.isEmpty) {
      return '전체 8대 문법';
    }
    final firstLabel = selectedCategories.first.displayLabel;
    if (selectedCategories.length == 1) {
      return firstLabel;
    }
    return '$firstLabel 외 ${selectedCategories.length - 1}개';
  }

  Future<void> _openFilterSheet(BuildContext context) async {
    final result = await showModalBottomSheet<Set<GrammarCategory>>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        return _GrammarFilterBottomSheet(initialSelected: selectedCategories);
      },
    );
    if (result != null && result.isNotEmpty) {
      onApply(result);
    }
  }
}

final class _GrammarFilterBottomSheet extends StatefulWidget {
  const _GrammarFilterBottomSheet({required this.initialSelected});

  final Set<GrammarCategory> initialSelected;

  @override
  State<_GrammarFilterBottomSheet> createState() =>
      _GrammarFilterBottomSheetState();
}

final class _GrammarFilterBottomSheetState
    extends State<_GrammarFilterBottomSheet> {
  late Set<GrammarCategory> _localSelected;

  @override
  void initState() {
    super.initState();
    _localSelected = Set<GrammarCategory>.of(widget.initialSelected);
  }

  bool get _isAllSelected =>
      _localSelected.length == GrammarCategory.values.length;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingLarge,
          0,
          AppDimensions.spacingLarge,
          AppDimensions.spacingLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Text('고교 핵심 문법 8대 카테고리', style: textTheme.titleMedium),
                TextButton(
                  onPressed: () {
                    setState(() {
                      if (_isAllSelected) {
                        _localSelected.clear();
                      } else {
                        _localSelected = GrammarCategory.values.toSet();
                      }
                    });
                  },
                  child: Text(_isAllSelected ? '선택 해제' : '전체 선택'),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Wrap(
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                for (final category in GrammarCategory.values)
                  FilterChip(
                    selected: _localSelected.contains(category),
                    label: Text(category.displayLabel),
                    onSelected: (_) {
                      setState(() {
                        if (!_localSelected.remove(category)) {
                          _localSelected.add(category);
                        }
                      });
                    },
                  ),
              ],
            ),
            if (_localSelected.isEmpty) ...<Widget>[
              const SizedBox(height: AppDimensions.spacingSmall),
              Text(
                '최소 1개 이상의 문법 카테고리를 선택해 주세요.',
                style: textTheme.bodySmall?.copyWith(color: colorScheme.error),
              ),
            ],
            const SizedBox(height: AppDimensions.spacingLarge),
            FilledButton(
              onPressed: _localSelected.isEmpty
                  ? null
                  : () => Navigator.of(context).pop(
                      Set<GrammarCategory>.unmodifiable(_localSelected),
                    ),
              child: Text('적용 (${_localSelected.length}개 선택)'),
            ),
          ],
        ),
      ),
    );
  }
}
