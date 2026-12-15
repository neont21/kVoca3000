import 'dart:math' as math;

import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_config.dart';

/// 공식 FSRS-5(Free Spaced Repetition Scheduler v5) 수식을 순수 불변 로직으로
/// 구현한 복습 스케줄링 UseCase입니다.
///
/// - 망각 곡선: `R(t, S) = (1 + (19/81) * (t / S))^-0.5`
/// - 목표 보존율 기반 간격: `I(R_target, S) = (S / (19/81)) * (R_target^-2 - 1)`
/// - 단기(Same-day) 안정성 갱신(`w[17]`, `w[18]`), 난이도 평균 회귀(`w[7]`),
///   ±5% 결정론적 Fuzz Factor 및 최대 간격 상한을 모두 반영합니다.
final class FsrsSchedulerUseCase {
  /// 기본 [FsrsConfig]를 주입받아 [FsrsSchedulerUseCase]를 생성합니다.
  const FsrsSchedulerUseCase({this.defaultConfig = const FsrsConfig()});

  static const double _decay = -0.5;
  static const double _factor = 19.0 / 81.0;
  static const double _minDifficulty = 1.0;
  static const double _maxDifficulty = 10.0;
  static const double _minStability = 0.1;

  /// FSRS-5 기억 안정성(`stability`) 상한값 (약 100년).
  ///
  /// 당일 반복 `Easy` 평가 시 지수 발산으로 `firestore.rules` 상한(`<= 1,000,000`)을
  /// 초과해 클라우드 동기화가 영구 실패하는 현상을 방지합니다.
  static const double maxStability = 36500.0;

  /// 별도 설정이 전달되지 않았을 때 사용하는 기본 FSRS-5 설정.
  final FsrsConfig defaultConfig;

  /// 현재 학습 상태 [current]에 평점 [rating]을 적용해 다음 [StudyProgress]를 산출합니다.
  ///
  /// 반환되는 인스턴스는 항상 UTC 시각으로 정규화되며 클라우드 동기화를 위해
  /// `isDirty = true`로 설정됩니다.
  StudyProgress reviewCard({
    required StudyProgress current,
    required ReviewRating rating,
    required DateTime reviewedAt,
    FsrsConfig? config,
  }) {
    final activeConfig = config ?? defaultConfig;
    final utcNow = reviewedAt.toUtc();
    final elapsedDays = _computeElapsedDays(current.lastReviewedAt, utcNow);

    if (current.state == FsrsState.newCard || current.repetitions == 0) {
      return _scheduleFirstReview(
        current: current,
        rating: rating,
        utcNow: utcNow,
        config: activeConfig,
      );
    }

    return _scheduleSubsequentReview(
      current: current,
      rating: rating,
      elapsedDays: elapsedDays,
      utcNow: utcNow,
      config: activeConfig,
    );
  }

  /// UI의 4개 평점 버튼에 표시할 각 평점별 예상 다음 복습 대기 시간을 계산합니다.
  Map<ReviewRating, Duration> previewIntervals({
    required StudyProgress current,
    required DateTime reviewedAt,
    FsrsConfig? config,
  }) {
    final utcNow = reviewedAt.toUtc();
    return Map<ReviewRating, Duration>.unmodifiable(<ReviewRating, Duration>{
      for (final rating in ReviewRating.values)
        rating: reviewCard(
          current: current,
          rating: rating,
          reviewedAt: utcNow,
          config: config,
        ).dueAt.difference(utcNow),
    });
  }

  /// 경과 일수 [elapsedDays]와 안정성 [stability]에 따른 현재 기억 회상 확률(0.0 ~ 1.0)을 계산합니다.
  double computeRetrievability({
    required int elapsedDays,
    required double stability,
  }) {
    if (stability <= 0) {
      return 0;
    }
    return math
        .pow(1.0 + _factor * (elapsedDays / stability), _decay)
        .toDouble();
  }

  StudyProgress _scheduleFirstReview({
    required StudyProgress current,
    required ReviewRating rating,
    required DateTime utcNow,
    required FsrsConfig config,
  }) {
    final weights = config.weights;
    final grade = rating.gradeValue;
    final initialStability = _clampStability(weights[grade - 1]);
    final initialDifficulty = _clampDifficulty(
      weights[4] - math.exp(weights[5] * (grade - 1)) + 1.0,
    );

    final (nextState, scheduledDays, dueAt, lapsesDelta) = switch (rating) {
      ReviewRating.again => (
        FsrsState.learning,
        0,
        utcNow.add(config.againRelearnStep),
        1,
      ),
      ReviewRating.hard => (
        FsrsState.learning,
        0,
        utcNow.add(config.hardLearningStep),
        0,
      ),
      ReviewRating.good || ReviewRating.easy => _buildReviewSchedule(
        wordId: current.wordId,
        nextRepetitions: 1,
        stability: initialStability,
        utcNow: utcNow,
        config: config,
      ),
    };

    return current.copyWith(
      stability: initialStability,
      difficulty: initialDifficulty,
      elapsedDays: 0,
      scheduledDays: scheduledDays,
      repetitions: current.repetitions + 1,
      lapses: current.lapses + lapsesDelta,
      state: nextState,
      dueAt: dueAt,
      lastReviewedAt: utcNow,
      updatedAt: utcNow,
      isDirty: true,
    );
  }

  StudyProgress _scheduleSubsequentReview({
    required StudyProgress current,
    required ReviewRating rating,
    required int elapsedDays,
    required DateTime utcNow,
    required FsrsConfig config,
  }) {
    final weights = config.weights;
    final grade = rating.gradeValue;
    final currentStability = _clampStability(current.stability);
    final currentDifficulty = _clampDifficulty(current.difficulty);

    // FSRS-5 난이도 갱신 + 선형 감쇠 + Easy 초기 난이도(D0(4))로의 평균 회귀
    final deltaDifficulty = -weights[6] * (grade - 3);
    final dampedDifficulty =
        currentDifficulty + deltaDifficulty * ((10.0 - currentDifficulty) / 9.0);
    final easyInitialDifficulty = _clampDifficulty(
      weights[4] - math.exp(weights[5] * 3.0) + 1.0,
    );
    final nextDifficulty = _clampDifficulty(
      weights[7] * easyInitialDifficulty +
          (1.0 - weights[7]) * dampedDifficulty,
    );

    final double nextStability;
    if (elapsedDays == 0) {
      // 단기(Same-day) 복습 안정성 갱신
      nextStability = _clampStability(
        currentStability * math.exp(weights[17] * (grade - 3 + weights[18])),
      );
    } else {
      final retrievability = computeRetrievability(
        elapsedDays: elapsedDays,
        stability: currentStability,
      );
      if (rating == ReviewRating.again) {
        final forgetStability =
            weights[11] *
            math.pow(nextDifficulty, -weights[12]).toDouble() *
            (math.pow(currentStability + 1.0, weights[13]).toDouble() - 1.0) *
            math.exp(weights[14] * (1.0 - retrievability));
        nextStability = _clampStability(
          math.min(forgetStability, currentStability),
        );
      } else {
        final hardPenalty = rating == ReviewRating.hard ? weights[15] : 1.0;
        final easyBonus = rating == ReviewRating.easy ? weights[16] : 1.0;
        final stabilityGrowth =
            1.0 +
            math.exp(weights[8]) *
                (11.0 - nextDifficulty) *
                math.pow(currentStability, -weights[9]).toDouble() *
                (math.exp(weights[10] * (1.0 - retrievability)) - 1.0) *
                hardPenalty *
                easyBonus;
        nextStability = _clampStability(currentStability * stabilityGrowth);
      }
    }

    final nextRepetitions = current.repetitions + 1;
    final (nextState, scheduledDays, dueAt, lapsesDelta) = switch (rating) {
      ReviewRating.again => (
        FsrsState.relearning,
        0,
        utcNow.add(config.againRelearnStep),
        1,
      ),
      ReviewRating.hard ||
      ReviewRating.good ||
      ReviewRating.easy => _buildReviewSchedule(
        wordId: current.wordId,
        nextRepetitions: nextRepetitions,
        stability: nextStability,
        utcNow: utcNow,
        config: config,
      ),
    };

    return current.copyWith(
      stability: nextStability,
      difficulty: nextDifficulty,
      elapsedDays: elapsedDays,
      scheduledDays: scheduledDays,
      repetitions: nextRepetitions,
      lapses: current.lapses + lapsesDelta,
      state: nextState,
      dueAt: dueAt,
      lastReviewedAt: utcNow,
      updatedAt: utcNow,
      isDirty: true,
    );
  }

  (FsrsState, int, DateTime, int) _buildReviewSchedule({
    required String wordId,
    required int nextRepetitions,
    required double stability,
    required DateTime utcNow,
    required FsrsConfig config,
  }) {
    final rawInterval =
        (stability / _factor) *
        (math.pow(config.desiredRetention, 1.0 / _decay).toDouble() - 1.0);
    final baseDays = rawInterval.round().clamp(1, config.maximumIntervalDays);
    final finalDays = config.enableFuzz
        ? _applyDeterministicFuzz(
            baseDays: baseDays,
            wordId: wordId,
            repetitions: nextRepetitions,
            maximumIntervalDays: config.maximumIntervalDays,
          )
        : baseDays;

    return (
      FsrsState.review,
      finalDays,
      utcNow.add(Duration(days: finalDays)),
      0,
    );
  }

  /// 3일 이상 간격에서 카드 몰림을 방지하기 위해 결정론적 해시 기반 ±5% 분산을 적용합니다.
  int _applyDeterministicFuzz({
    required int baseDays,
    required String wordId,
    required int repetitions,
    required int maximumIntervalDays,
  }) {
    if (baseDays < 3) {
      return baseDays;
    }
    final delta = math.max(1, (baseDays * 0.05).round());
    final span = (delta * 2) + 1;
    final hashSeed = Object.hash(wordId, repetitions).abs();
    final offset = (hashSeed % span) - delta;
    return (baseDays + offset).clamp(1, maximumIntervalDays);
  }

  int _computeElapsedDays(DateTime? lastReviewedAt, DateTime utcNow) {
    if (lastReviewedAt == null) {
      return 0;
    }
    final differenceDays = utcNow.difference(lastReviewedAt.toUtc()).inDays;
    return math.max(0, differenceDays);
  }

  double _clampDifficulty(double rawDifficulty) {
    return rawDifficulty.clamp(_minDifficulty, _maxDifficulty).toDouble();
  }

  double _clampStability(double rawStability) {
    if (!rawStability.isFinite) {
      return maxStability;
    }
    return rawStability.clamp(_minStability, maxStability).toDouble();
  }
}
