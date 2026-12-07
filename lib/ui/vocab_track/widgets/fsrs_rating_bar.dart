import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/ui/vocab_study_keyboard_handler.dart';
import 'package:material_ui/material_ui.dart';

/// FSRS-5 4단계 회상 평점(`다시 / 어려움 / 알맞음 / 쉬움`)과 예상 복습 간격을
/// 표시하는 하단 액션 바 위젯입니다.
final class FsrsRatingBar extends StatelessWidget {
  /// [FsrsRatingBar] 인스턴스를 생성합니다.
  const FsrsRatingBar({
    super.key,
    required this.intervalPreviews,
    required this.onRate,
    this.ratings = ReviewRating.values,
    this.customLabels = const <ReviewRating, String>{},
    this.shortcutHints = const <ReviewRating, String>{},
    this.showInterval = true,
  });

  /// 각 평점별 예상 다음 복습 대기 시간 맵.
  final Map<ReviewRating, Duration> intervalPreviews;

  /// 사용자가 평점 버튼을 탭했을 때 호출할 콜백.
  final ValueChanged<ReviewRating> onRate;

  /// 표시할 평점 목록. 기본값은 전체 4단계입니다.
  final List<ReviewRating> ratings;

  /// 특정 평점의 기본 라벨을 대체할 사용자 친화적 라벨 맵 (예: 퀴즈 확신도).
  final Map<ReviewRating, String> customLabels;

  /// 키보드 모드 활성화 시 버튼에 표시할 단축키 힌트 맵 (비어 있으면 숨김).
  final Map<ReviewRating, String> shortcutHints;

  /// 버튼 하단에 예상 다음 복습 간격을 표시할지 여부.
  ///
  /// `true`라도 표시 대상 평점들의 간격 문자열이 모두 동일하면(예: 당일 재복습 시 모두 `1일`)
  /// 무의미한 중복 표기를 피하기 위해 자동으로 숨깁니다.
  final bool showInterval;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learningTheme = theme.extension<LearningSemanticTheme>()!;
    final formattedIntervals = <ReviewRating, String>{
      for (final rating in ratings)
        rating: _formatDuration(intervalPreviews[rating]),
    };
    final hasDistinctIntervals = formattedIntervals.values.toSet().length > 1;
    final shouldShowInterval = showInterval && hasDistinctIntervals;

    return Row(
      children: <Widget>[
        for (final rating in ratings) ...<Widget>[
          if (rating != ratings.first)
            const SizedBox(width: AppDimensions.spacingSmall),
          Expanded(
            child: _RatingButton(
              label: customLabels[rating] ?? rating.displayLabel,
              shortcutHint: shortcutHints[rating],
              intervalLabel: shouldShowInterval
                  ? formattedIntervals[rating]
                  : null,
              foregroundColor: _foregroundFor(learningTheme, rating),
              backgroundColor: _containerFor(learningTheme, rating),
              onPressed: () => onRate(rating),
            ),
          ),
        ],
      ],
    );
  }

  Color _foregroundFor(LearningSemanticTheme theme, ReviewRating rating) {
    return switch (rating) {
      ReviewRating.again => theme.ratingAgainForeground,
      ReviewRating.hard => theme.ratingHardForeground,
      ReviewRating.good => theme.ratingGoodForeground,
      ReviewRating.easy => theme.ratingEasyForeground,
    };
  }

  Color _containerFor(LearningSemanticTheme theme, ReviewRating rating) {
    return switch (rating) {
      ReviewRating.again => theme.ratingAgainContainer,
      ReviewRating.hard => theme.ratingHardContainer,
      ReviewRating.good => theme.ratingGoodContainer,
      ReviewRating.easy => theme.ratingEasyContainer,
    };
  }

  String _formatDuration(Duration? duration) {
    if (duration == null) {
      return '-';
    }
    if (duration.inDays >= 1) {
      return '${duration.inDays}일';
    }
    if (duration.inHours >= 1) {
      return '${duration.inHours}시간';
    }
    return '${duration.inMinutes}분';
  }
}

final class _RatingButton extends StatelessWidget {
  const _RatingButton({
    required this.label,
    required this.shortcutHint,
    required this.intervalLabel,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.onPressed,
  });

  final String label;
  final String? shortcutHint;
  final String? intervalLabel;
  final Color foregroundColor;
  final Color backgroundColor;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingExtraSmall,
          vertical: AppDimensions.spacingMedium,
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                if (shortcutHint != null) ...<Widget>[
                  KeycapHintBadge(
                    label: shortcutHint!,
                    foregroundColor: foregroundColor,
                  ),
                  const SizedBox(width: AppDimensions.spacingExtraSmall),
                ],
                Text(
                  label,
                  maxLines: 1,
                  style: textTheme.labelLarge?.copyWith(color: foregroundColor),
                ),
              ],
            ),
          ),
          if (intervalLabel != null) ...<Widget>[
            const SizedBox(height: AppDimensions.spacingExtraSmall),
            FittedBox(
              fit: BoxFit.scaleDown,
              child: Text(
                intervalLabel!,
                maxLines: 1,
                style: textTheme.labelSmall?.copyWith(color: foregroundColor),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
