import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/ui/adaptive_layout.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// 2022 개정 교육과정 8대 문법 카테고리를 끊어 읽기 독해 난이도 순 4단계로 묶은
/// 로드맵 그룹 메타데이터입니다.
final class _GrammarRoadmapStep {
  const _GrammarRoadmapStep({
    required this.stepBadge,
    required this.title,
    required this.subtitle,
    required this.categories,
  });

  final String stepBadge;
  final String title;
  final String subtitle;
  final List<GrammarCategory> categories;

  static const List<_GrammarRoadmapStep> steps = <_GrammarRoadmapStep>[
    _GrammarRoadmapStep(
      stepBadge: 'Step 1',
      title: '문장의 뼈대',
      subtitle: '긴 문장에서 진짜 주어(S)와 동사(V) 찾기',
      categories: <GrammarCategory>[
        GrammarCategory.nounsAndPronouns,
        GrammarCategory.sentencePatternsAndVoice,
      ],
    ),
    _GrammarRoadmapStep(
      stepBadge: 'Step 2',
      title: '동사의 확장',
      subtitle: '동작의 시점과 가능성·가정 뉘앙스 파악',
      categories: <GrammarCategory>[
        GrammarCategory.tensesAndModals,
        GrammarCategory.conditionalsAndSpeech,
      ],
    ),
    _GrammarRoadmapStep(
      stepBadge: 'Step 3',
      title: '구와 절의 결합',
      subtitle: '명사 뒤·콤마 앞뒤의 긴 수식어구 덩어리 묶기',
      categories: <GrammarCategory>[
        GrammarCategory.nonFiniteVerbs,
        GrammarCategory.relativesAndConjunctions,
      ],
    ),
    _GrammarRoadmapStep(
      stepBadge: 'Step 4',
      title: '비교와 어순 변형',
      subtitle: '비교 표현과 도치·강조로 변형된 어순 바로잡기',
      categories: <GrammarCategory>[
        GrammarCategory.comparisonAndDegree,
        GrammarCategory.specialConstructions,
      ],
    ),
  ];
}

/// 고교 핵심 문법 8대 카테고리 필터 요약 바 및 4단계 독해 로드맵 바텀시트 선택기 위젯입니다.
///
/// 기본 상태는 8대 카테고리 전체 선택이며, 바텀시트에서 4단계 독해 흐름과
/// 카테고리별 완료 진도를 확인한 뒤 개별 카테고리를 선택해 `적용`할 수 있습니다.
final class GrammarCategoryFilterBar extends StatelessWidget {
  /// [GrammarCategoryFilterBar] 인스턴스를 생성합니다.
  const GrammarCategoryFilterBar({
    super.key,
    required this.selectedCategories,
    this.categoryProgress =
        const <GrammarCategory, GrammarCategoryProgress>{},
    required this.onApply,
    required this.onSelectAll,
  });

  /// 현재 적용된 문법 카테고리 집합 (기본값: 8대 카테고리 전체).
  final Set<GrammarCategory> selectedCategories;

  /// 8대 문법 카테고리별 전체·완료·오답 문장 수 요약.
  final Map<GrammarCategory, GrammarCategoryProgress> categoryProgress;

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
      builder: (sheetContext) {
        return _GrammarRoadmapFilterSheet(
          initialSelected: selectedCategories,
          categoryProgress: categoryProgress,
        );
      },
    );
    if (result != null && result.isNotEmpty) {
      onApply(result);
    }
  }
}

final class _GrammarRoadmapFilterSheet extends StatefulWidget {
  const _GrammarRoadmapFilterSheet({
    required this.initialSelected,
    required this.categoryProgress,
  });

  final Set<GrammarCategory> initialSelected;
  final Map<GrammarCategory, GrammarCategoryProgress> categoryProgress;

  @override
  State<_GrammarRoadmapFilterSheet> createState() =>
      _GrammarRoadmapFilterSheetState();
}

final class _GrammarRoadmapFilterSheetState
    extends State<_GrammarRoadmapFilterSheet> {
  late Set<GrammarCategory> _localSelected;

  @override
  void initState() {
    super.initState();
    _localSelected = Set<GrammarCategory>.of(widget.initialSelected);
  }

  bool get _isAllSelected =>
      _localSelected.length == GrammarCategory.values.length;

  void _toggleCategory(GrammarCategory category) {
    setState(() {
      if (!_localSelected.remove(category)) {
        _localSelected.add(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    final colorScheme = theme.colorScheme;
    final maxHeight = MediaQuery.sizeOf(context).height * 0.82;

    return SafeArea(
      top: false,
      left: false,
      right: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxHeight),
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
                  Semantics(
                    header: true,
                    child: Text('구문·문법 4단계 로드맵', style: textTheme.titleMedium),
                  ),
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
              const SizedBox(height: AppDimensions.spacingSmall),
              Flexible(
                child: ListView.separated(
                  shrinkWrap: true,
                  itemCount: _GrammarRoadmapStep.steps.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppDimensions.spacingLarge),
                  itemBuilder: (context, index) {
                    final step = _GrammarRoadmapStep.steps[index];
                    return _RoadmapStepSection(
                      step: step,
                      selectedCategories: _localSelected,
                      categoryProgress: widget.categoryProgress,
                      onToggleCategory: _toggleCategory,
                    );
                  },
                ),
              ),
              if (_localSelected.isEmpty) ...<Widget>[
                const SizedBox(height: AppDimensions.spacingSmall),
                Text(
                  '최소 1개 이상의 문법 카테고리를 선택해 주세요.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colorScheme.error,
                  ),
                ),
              ],
              const SizedBox(height: AppDimensions.spacingMedium),
              FilledButton(
                onPressed: _localSelected.isEmpty
                    ? null
                    : () => Navigator.of(context).pop(
                        Set<GrammarCategory>.unmodifiable(_localSelected),
                      ),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(
                    AppDimensions.minTouchTargetSize,
                  ),
                ),
                child: Text('적용 (${_localSelected.length}개 선택)'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

final class _RoadmapStepSection extends StatelessWidget {
  const _RoadmapStepSection({
    required this.step,
    required this.selectedCategories,
    required this.categoryProgress,
    required this.onToggleCategory,
  });

  final _GrammarRoadmapStep step;
  final Set<GrammarCategory> selectedCategories;
  final Map<GrammarCategory, GrammarCategoryProgress> categoryProgress;
  final ValueChanged<GrammarCategory> onToggleCategory;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Semantics(
          header: true,
          child: Row(
            children: <Widget>[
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
                  step.stepBadge,
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSecondaryContainer,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spacingSmall),
              Expanded(
                child: Text(
                  step.title,
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppDimensions.spacingExtraSmall),
        Text(
          step.subtitle,
          style: textTheme.bodySmall?.copyWith(
            color: colorScheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: AppDimensions.spacingSmall),
        for (var index = 0; index < step.categories.length; index++) ...<Widget>[
          _RoadmapCategoryTile(
            category: step.categories[index],
            isSelected: selectedCategories.contains(step.categories[index]),
            progress: categoryProgress[step.categories[index]],
            onTap: () => onToggleCategory(step.categories[index]),
          ),
          if (index < step.categories.length - 1)
            const SizedBox(height: AppDimensions.spacingSmall),
        ],
      ],
    );
  }
}

final class _RoadmapCategoryTile extends StatelessWidget {
  const _RoadmapCategoryTile({
    required this.category,
    required this.isSelected,
    required this.progress,
    required this.onTap,
  });

  final GrammarCategory category;
  final bool isSelected;
  final GrammarCategoryProgress? progress;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final mastered = progress?.masteredCount ?? 0;
    final total = progress?.totalCount ?? 0;
    final wrong = progress?.wrongCount ?? 0;
    final ratio = progress?.masteryRatio ?? 0;

    return Semantics(
      button: true,
      checked: isSelected,
      child: Material(
        color: isSelected
            ? colorScheme.primaryContainer.withValues(alpha: 0.35)
            : colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusMedium,
          side: BorderSide(
            color: isSelected ? colorScheme.primary : colorScheme.outlineVariant,
            width: AppDimensions.borderWidthThin,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spacingMedium,
              vertical: AppDimensions.spacingSmall,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Icon(
                      isSelected
                          ? Icons.check_circle_rounded
                          : Icons.radio_button_unchecked_rounded,
                      size: 20,
                      color: isSelected
                          ? colorScheme.primary
                          : colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(width: AppDimensions.spacingSmall),
                    Expanded(
                      child: Text(
                        category.displayLabel,
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.w500,
                        ),
                      ),
                    ),
                    if (wrong > 0) ...<Widget>[
                      Text(
                        '오답 $wrong',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.error,
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spacingSmall),
                    ],
                    if (total > 0)
                      Text(
                        '$mastered / $total',
                        style: textTheme.labelSmall?.copyWith(
                          color: colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
                if (total > 0) ...<Widget>[
                  const SizedBox(height: AppDimensions.spacingSmall),
                  ExcludeSemantics(
                    child: ClipRRect(
                      borderRadius: AppDimensions.borderRadiusExtraSmall,
                      child: LinearProgressIndicator(
                        value: ratio,
                        minHeight: 4,
                        backgroundColor: colorScheme.surfaceContainerHighest,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
