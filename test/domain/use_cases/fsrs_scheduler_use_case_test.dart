import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_config.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_scheduler_use_case.dart';

void main() {
  const scheduler = FsrsSchedulerUseCase();
  final baseTime = DateTime.utc(2026, 12, 1, 9);

  group('FsrsSchedulerUseCase', () {
    test('신규 카드 첫 평점에 따라 올바른 상태와 복습 간격이 계산된다', () {
      final initial = StudyProgress.initial(wordId: 'w_0012', now: baseTime);

      final againResult = scheduler.reviewCard(
        current: initial,
        rating: ReviewRating.again,
        reviewedAt: baseTime,
      );
      expect(againResult.state, FsrsState.learning);
      expect(againResult.lapses, 1);
      expect(againResult.dueAt, baseTime.add(const Duration(minutes: 10)));
      expect(againResult.isDirty, isTrue);

      final hardResult = scheduler.reviewCard(
        current: initial,
        rating: ReviewRating.hard,
        reviewedAt: baseTime,
      );
      expect(hardResult.state, FsrsState.learning);
      expect(hardResult.dueAt, baseTime.add(const Duration(hours: 12)));

      final goodResult = scheduler.reviewCard(
        current: initial,
        rating: ReviewRating.good,
        reviewedAt: baseTime,
      );
      expect(goodResult.state, FsrsState.review);
      expect(goodResult.scheduledDays, greaterThanOrEqualTo(1));

      final easyResult = scheduler.reviewCard(
        current: initial,
        rating: ReviewRating.easy,
        reviewedAt: baseTime,
      );
      expect(easyResult.state, FsrsState.review);
      expect(easyResult.scheduledDays, greaterThan(goodResult.scheduledDays));
    });

    test('복습 누적 시 안정성이 증가하고 오답(Again) 시 relearning 전환 및 lapses가 증가한다', () {
      const noFuzzConfig = FsrsConfig(enableFuzz: false);
      final initial = StudyProgress.initial(wordId: 'w_0012', now: baseTime);

      final firstGood = scheduler.reviewCard(
        current: initial,
        rating: ReviewRating.good,
        reviewedAt: baseTime,
        config: noFuzzConfig,
      );
      final secondReviewTime = firstGood.dueAt;
      final secondGood = scheduler.reviewCard(
        current: firstGood,
        rating: ReviewRating.good,
        reviewedAt: secondReviewTime,
        config: noFuzzConfig,
      );

      expect(secondGood.stability, greaterThan(firstGood.stability));
      expect(secondGood.scheduledDays, greaterThan(firstGood.scheduledDays));
      expect(secondGood.repetitions, 2);

      final lapsed = scheduler.reviewCard(
        current: secondGood,
        rating: ReviewRating.again,
        reviewedAt: secondGood.dueAt,
        config: noFuzzConfig,
      );
      expect(lapsed.state, FsrsState.relearning);
      expect(lapsed.lapses, 1);
      expect(lapsed.stability, lessThanOrEqualTo(secondGood.stability));
    });

    test('최대 복습 간격 상한(365일)을 절대 초과하지 않는다', () {
      final veryStable = StudyProgress(
        wordId: 'w_0012',
        stability: 5000,
        difficulty: 2.0,
        elapsedDays: 200,
        scheduledDays: 365,
        repetitions: 15,
        lapses: 0,
        state: FsrsState.review,
        dueAt: baseTime,
        lastReviewedAt: baseTime.subtract(const Duration(days: 200)),
        updatedAt: baseTime,
      );

      final reviewed = scheduler.reviewCard(
        current: veryStable,
        rating: ReviewRating.easy,
        reviewedAt: baseTime,
      );
      expect(reviewed.scheduledDays, lessThanOrEqualTo(365));
    });

    test('previewIntervals가 4개 평점 모두의 예상 대기 시간을 반환한다', () {
      final initial = StudyProgress.initial(wordId: 'w_0012', now: baseTime);
      final previews = scheduler.previewIntervals(
        current: initial,
        reviewedAt: baseTime,
      );

      expect(previews.keys, containsAll(ReviewRating.values));
      expect(previews[ReviewRating.again], const Duration(minutes: 10));
      expect(previews[ReviewRating.hard], const Duration(hours: 12));
    });

    test('당일 Easy를 35회 연속 평가해도 stability가 maxStability 상한 이내로 유지된다', () {
      var progress = StudyProgress.initial(wordId: 'w_cap', now: baseTime);

      for (var index = 0; index < 35; index += 1) {
        progress = scheduler.reviewCard(
          current: progress,
          rating: ReviewRating.easy,
          reviewedAt: baseTime.add(Duration(seconds: index)),
        );
      }

      expect(progress.stability.isFinite, isTrue);
      expect(progress.stability, lessThanOrEqualTo(FsrsSchedulerUseCase.maxStability));
      expect(progress.stability, lessThanOrEqualTo(1000000.0));
      expect(progress.scheduledDays, lessThanOrEqualTo(365));
    });
  });
}
