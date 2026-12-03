import 'dart:math' as math;

import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/home/view_models/home_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// 홈 대시보드 상단에 최근 16주 정사각형 학습 잔디 히트맵과 오늘의 학습량·연속 학습일을 표시하는 카드입니다.
final class StudyHeatmapCard extends StatelessWidget {
  /// [StudyHeatmapCard] 인스턴스를 생성합니다.
  const StudyHeatmapCard({
    super.key,
    required this.todayVocabCount,
    required this.todayGrammarCount,
    required this.currentStreakDays,
    required this.hasMetDailyGoal,
    required this.heatmapDays,
  });

  /// 오늘 학습한 단어 수 (1세트 기준: 20개).
  final int todayVocabCount;

  /// 오늘 풀이한 구문 문장 수 (1세트 기준: 5문장).
  final int todayGrammarCount;

  /// 현재 연속 학습일 수.
  final int currentStreakDays;

  /// 오늘 1세트(환산 20점 이상) 목표 달성 여부.
  final bool hasMetDailyGoal;

  /// 월요일 시작 기준 최근 16주(112칸) 학습 잔디 데이터.
  final List<StudyHeatmapDay> heatmapDays;

  static const int _daysPerWeek = 7;
  static const int _dailyVocabGoal = 20;
  static const int _dailyGrammarGoal = 5;
  static const double _cellGap = 3;
  static const double _weekdayLabelWidth = 18;
  static const double _monthHeaderHeight = 16;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>()!;
    final activeDayCount = heatmapDays
        .where((day) => !day.isFuture && day.activityScore > 0)
        .length;

    return Card(
      child: Padding(
        padding: AppDimensions.cardPadding,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingSmall,
              children: <Widget>[
                Semantics(
                  header: true,
                  child: Text('학습 기록', style: textTheme.titleMedium),
                ),
                _StreakBadge(
                  streakDays: currentStreakDays,
                  hasMetDailyGoal: hasMetDailyGoal,
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Row(
              children: <Widget>[
                Expanded(
                  child: _TodayMetricTile(
                    label: '오늘 단어',
                    count: todayVocabCount,
                    goal: _dailyVocabGoal,
                    unit: '개',
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingMedium),
                Expanded(
                  child: _TodayMetricTile(
                    label: '오늘 구문',
                    count: todayGrammarCount,
                    goal: _dailyGrammarGoal,
                    unit: '문장',
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingLarge),
            Semantics(
              container: true,
              label: '최근 16주 학습 잔디, 총 $activeDayCount일 학습 기록',
              excludeSemantics: true,
              child: _SquareHeatmapGrid(
                heatmapDays: heatmapDays,
                semanticTheme: semanticTheme,
                colorScheme: colorScheme,
                textTheme: textTheme,
              ),
            ),
            const SizedBox(height: AppDimensions.spacingMedium),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppDimensions.spacingSmall,
              runSpacing: AppDimensions.spacingExtraSmall,
              children: <Widget>[
                Text(
                  '1세트 = 단어 20 · 구문 5',
                  style: textTheme.labelSmall?.copyWith(
                    color: colorScheme.onSurfaceVariant,
                  ),
                ),
                ExcludeSemantics(
                  child: _HeatmapLegend(
                    semanticTheme: semanticTheme,
                    textTheme: textTheme,
                    colorScheme: colorScheme,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

final class _TodayMetricTile extends StatelessWidget {
  const _TodayMetricTile({
    required this.label,
    required this.count,
    required this.goal,
    required this.unit,
  });

  final String label;
  final int count;
  final int goal;
  final String unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textTheme = theme.textTheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>()!;
    final progress = (count / goal).clamp(0.0, 1.0);
    final isCompleted = count >= goal;

    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMedium,
          vertical: AppDimensions.spacingSmall,
        ),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerLow,
          borderRadius: AppDimensions.borderRadiusMedium,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: <Widget>[
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelMedium?.copyWith(
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(width: AppDimensions.spacingExtraSmall),
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerRight,
                    child: Text(
                      '$count / $goal$unit',
                      maxLines: 1,
                      style: textTheme.labelLarge?.copyWith(
                        color: isCompleted
                            ? semanticTheme.correctForeground
                            : colorScheme.onSurface,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spacingSmall),
            ExcludeSemantics(
              child: ClipRRect(
                borderRadius: AppDimensions.borderRadiusExtraSmall,
                child: LinearProgressIndicator(
                  value: progress,
                  minHeight: AppDimensions.spacingExtraSmall,
                  color: isCompleted
                      ? semanticTheme.heatmapLevel4
                      : colorScheme.primary,
                  backgroundColor: colorScheme.surfaceContainerHighest,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

final class _StreakBadge extends StatelessWidget {
  const _StreakBadge({
    required this.streakDays,
    required this.hasMetDailyGoal,
  });

  final int streakDays;
  final bool hasMetDailyGoal;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final semanticTheme = theme.extension<LearningSemanticTheme>()!;

    final backgroundColor = hasMetDailyGoal
        ? semanticTheme.correctContainer
        : colorScheme.secondaryContainer;
    final foregroundColor = hasMetDailyGoal
        ? semanticTheme.correctForeground
        : colorScheme.onSecondaryContainer;
    final label = hasMetDailyGoal
        ? '오늘 목표 달성 · 연속 $streakDays일'
        : '연속 $streakDays일';

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spacingSmall,
        vertical: AppDimensions.spacingExtraSmall,
      ),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: AppDimensions.borderRadiusSmall,
      ),
      child: Text(
        label,
        style: theme.textTheme.labelMedium?.copyWith(
          color: foregroundColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

final class _SquareHeatmapGrid extends StatelessWidget {
  const _SquareHeatmapGrid({
    required this.heatmapDays,
    required this.semanticTheme,
    required this.colorScheme,
    required this.textTheme,
  });

  final List<StudyHeatmapDay> heatmapDays;
  final LearningSemanticTheme semanticTheme;
  final ColorScheme colorScheme;
  final TextTheme textTheme;

  static const List<String> _weekdayLabels = <String>[
    '월',
    '화',
    '수',
    '목',
    '금',
    '토',
    '일',
  ];

  @override
  Widget build(BuildContext context) {
    final weekCount = heatmapDays.length ~/ StudyHeatmapCard._daysPerWeek;
    if (weekCount == 0) {
      return const SizedBox.shrink();
    }

    final monthLabels = _buildMonthLabels(weekCount);

    return LayoutBuilder(
      builder: (context, constraints) {
        final gridWidth =
            constraints.maxWidth -
            StudyHeatmapCard._weekdayLabelWidth -
            AppDimensions.spacingSmall;
        final totalGapWidth = StudyHeatmapCard._cellGap * (weekCount - 1);
        final cellSize = math.max(
          8.0,
          math.min(24.0, (gridWidth - totalGapWidth) / weekCount),
        );

        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            SizedBox(
              width: StudyHeatmapCard._weekdayLabelWidth,
              child: Column(
                children: <Widget>[
                  const SizedBox(
                    height:
                        StudyHeatmapCard._monthHeaderHeight +
                        AppDimensions.spacingExtraSmall,
                  ),
                  for (
                    var dayRow = 0;
                    dayRow < StudyHeatmapCard._daysPerWeek;
                    dayRow++
                  ) ...<Widget>[
                    SizedBox(
                      height: cellSize,
                      child: Center(
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            _weekdayLabels[dayRow],
                            style: textTheme.labelSmall?.copyWith(
                              color: colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ),
                    ),
                    if (dayRow < StudyHeatmapCard._daysPerWeek - 1)
                      const SizedBox(height: StudyHeatmapCard._cellGap),
                  ],
                ],
              ),
            ),
            const SizedBox(width: AppDimensions.spacingSmall),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    height: StudyHeatmapCard._monthHeaderHeight,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: <Widget>[
                        for (final entry in monthLabels.entries)
                          if (entry.key == weekCount - 1)
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Text(
                                entry.value,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            )
                          else
                            Positioned(
                              left:
                                  entry.key *
                                  (cellSize + StudyHeatmapCard._cellGap),
                              top: 0,
                              child: Text(
                                entry.value,
                                style: textTheme.labelSmall?.copyWith(
                                  color: colorScheme.onSurfaceVariant,
                                ),
                              ),
                            ),
                      ],
                    ),
                  ),
                  const SizedBox(height: AppDimensions.spacingExtraSmall),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      for (
                        var weekIndex = 0;
                        weekIndex < weekCount;
                        weekIndex++
                      ) ...<Widget>[
                        Column(
                          children: <Widget>[
                            for (
                              var dayRow = 0;
                              dayRow < StudyHeatmapCard._daysPerWeek;
                              dayRow++
                            ) ...<Widget>[
                              _HeatmapSquareCell(
                                day: heatmapDays[(weekIndex * 7) + dayRow],
                                size: cellSize,
                                semanticTheme: semanticTheme,
                                colorScheme: colorScheme,
                              ),
                              if (dayRow < StudyHeatmapCard._daysPerWeek - 1)
                                const SizedBox(
                                  height: StudyHeatmapCard._cellGap,
                                ),
                            ],
                          ],
                        ),
                        if (weekIndex < weekCount - 1)
                          const SizedBox(width: StudyHeatmapCard._cellGap),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  /// 각 월이 처음 등장하거나 1일이 포함된 주 컬럼 인덱스에 월 라벨(`9월`, `12월` 등)을 매핑합니다.
  Map<int, String> _buildMonthLabels(int weekCount) {
    final labels = <int, String>{};
    int? previousMonth;
    int? lastLabeledWeek;

    for (var weekIndex = 0; weekIndex < weekCount; weekIndex++) {
      final weekDays = heatmapDays.sublist(
        weekIndex * StudyHeatmapCard._daysPerWeek,
        (weekIndex + 1) * StudyHeatmapCard._daysPerWeek,
      );
      // 해당 주에 새 달의 1일이 포함되면 그 달을, 아니면 주 시작일의 달을 기준으로 삼습니다.
      final firstOfMonth = weekDays
          .where((day) => !day.isFuture && day.date.day == 1)
          .firstOrNull;
      final weekMonth = firstOfMonth?.date.month ?? weekDays.first.date.month;

      if (previousMonth != weekMonth) {
        // 인접한 주에 라벨이 겹치지 않도록 최소 2주 간격을 유지합니다.
        if (lastLabeledWeek == null || weekIndex - lastLabeledWeek >= 2) {
          labels[weekIndex] = '$weekMonth월';
          lastLabeledWeek = weekIndex;
        }
        previousMonth = weekMonth;
      }
    }
    return labels;
  }
}

final class _HeatmapSquareCell extends StatelessWidget {
  const _HeatmapSquareCell({
    required this.day,
    required this.size,
    required this.semanticTheme,
    required this.colorScheme,
  });

  final StudyHeatmapDay day;
  final double size;
  final LearningSemanticTheme semanticTheme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    if (day.isFuture) {
      return SizedBox(width: size, height: size);
    }

    final tooltipMessage = day.activityScore == 0
        ? '${day.dateKey} · 학습 기록 없음'
        : '${day.dateKey} · 단어 ${day.vocabCount}개 · 구문 ${day.grammarCount}문장';

    return Tooltip(
      message: tooltipMessage,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: semanticTheme.heatmapColorForLevel(day.heatmapLevel),
          borderRadius: AppDimensions.borderRadiusExtraSmall,
          border: day.isToday
              ? Border.all(
                  color: colorScheme.primary,
                  width: AppDimensions.borderWidthFocused,
                )
              : null,
        ),
      ),
    );
  }
}

final class _HeatmapLegend extends StatelessWidget {
  const _HeatmapLegend({
    required this.semanticTheme,
    required this.textTheme,
    required this.colorScheme,
  });

  final LearningSemanticTheme semanticTheme;
  final TextTheme textTheme;
  final ColorScheme colorScheme;

  @override
  Widget build(BuildContext context) {
    final labelStyle = textTheme.labelSmall?.copyWith(
      color: colorScheme.onSurfaceVariant,
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Text('적음', style: labelStyle),
        const SizedBox(width: AppDimensions.spacingExtraSmall),
        for (var level = 0; level <= 4; level++) ...<Widget>[
          Container(
            width: AppDimensions.spacingMedium,
            height: AppDimensions.spacingMedium,
            decoration: BoxDecoration(
              color: semanticTheme.heatmapColorForLevel(level),
              borderRadius: AppDimensions.borderRadiusExtraSmall,
            ),
          ),
          if (level < 4) const SizedBox(width: StudyHeatmapCard._cellGap),
        ],
        const SizedBox(width: AppDimensions.spacingExtraSmall),
        Text('많음', style: labelStyle),
      ],
    );
  }
}
