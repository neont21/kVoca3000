import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:material_ui/material_ui.dart';

/// FSRS-5 4단계 회상 평점(`다시 / 어려움 / 알맞음 / 쉬움`)과 예상 복습 간격을
/// 표시하는 하단 액션 바 위젯입니다.
final class FsrsRatingBar extends StatelessWidget {
  /// [FsrsRatingBar] 인스턴스를 생성합니다.
  const FsrsRatingBar({
    super.key,
    required this.intervalPreviews,
    required this.onRate,
  });

  /// 각 평점별 예상 다음 복습 대기 시간 맵.
  final Map<ReviewRating, Duration> intervalPreviews;

  /// 사용자가 평점 버튼을 탭했을 때 호출할 콜백.
  final ValueChanged<ReviewRating> onRate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final learningTheme = theme.extension<LearningSemanticTheme>()!;

    return Row(
      children: <Widget>[
        for (final rating in ReviewRating.values) ...<Widget>[
          if (rating != ReviewRating.values.first)
            const SizedBox(width: AppDimensions.spacingSmall),
          Expanded(
            child: _RatingButton(
              rating: rating,
              intervalLabel: _formatDuration(intervalPreviews[rating]),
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
    required this.rating,
    required this.intervalLabel,
    required this.foregroundColor,
    required this.backgroundColor,
    required this.onPressed,
  });

  final ReviewRating rating;
  final String intervalLabel;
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
          Text(
            rating.displayLabel,
            style: textTheme.labelLarge?.copyWith(color: foregroundColor),
          ),
          const SizedBox(height: AppDimensions.spacingExtraSmall),
          Text(
            intervalLabel,
            style: textTheme.labelSmall?.copyWith(color: foregroundColor),
          ),
        ],
      ),
    );
  }
}
