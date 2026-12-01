import 'package:flutter/foundation.dart';

/// FSRS-5 간격 반복 스케줄러의 파라미터 및 학습 상한을 보관하는 불변 설정 모델입니다.
///
/// 기본값은 공식 FSRS-5 19개 가중치(`w[0]..w[18]`), 목표 기억 보존율 `0.90`,
/// 최대 복습 간격 `365`일, 일일 신규 단어 `20`개, 일일 복습 `100`개,
/// 복습 몰림 방지를 위한 ±5% Fuzz Factor 활성화를 사용합니다.
@immutable
final class FsrsConfig {
  /// [FsrsConfig] 인스턴스를 생성합니다.
  const FsrsConfig({
    this.weights = defaultWeights,
    this.desiredRetention = 0.90,
    this.maximumIntervalDays = 365,
    this.dailyNewWordLimit = 20,
    this.dailyReviewLimit = 100,
    this.enableFuzz = true,
    this.againRelearnStep = const Duration(minutes: 10),
    this.hardLearningStep = const Duration(hours: 12),
  }) : assert(
         desiredRetention > 0.0 && desiredRetention < 1.0,
         '목표 기억 보존율은 0 초과 1 미만이어야 합니다.',
       ),
       assert(maximumIntervalDays >= 1, '최대 복습 간격은 1일 이상이어야 합니다.');

  /// 공식 FSRS-5 기본 19개 파라미터 (`w[0]` ~ `w[18]`).
  static const List<double> defaultWeights = <double>[
    0.40255,
    1.18385,
    3.173,
    15.69105,
    7.1949,
    0.5345,
    1.4604,
    0.0046,
    1.54575,
    0.1192,
    1.01925,
    1.9395,
    0.11,
    0.29605,
    2.2698,
    0.2315,
    2.9898,
    0.51655,
    0.6621,
  ];

  /// FSRS-5 19개 가중치 목록.
  final List<double> weights;

  /// 목표 기억 보존율 (기본 0.90 = 90%).
  final double desiredRetention;

  /// 장기 복습 최대 간격 상한 (일 단위, 기본 365일).
  final int maximumIntervalDays;

  /// 하루에 신규 도입할 최대 단어 수 (기본 20개).
  final int dailyNewWordLimit;

  /// 하루에 노출할 최대 복습 카드 수 (기본 100개).
  final int dailyReviewLimit;

  /// 3일 이상 간격에서 동일 날짜 복습 몰림을 방지하는 ±5% 분산 활성화 여부.
  final bool enableFuzz;

  /// `Again` 평점 시 단기 재학습 대기 시간 (기본 10분).
  final Duration againRelearnStep;

  /// 신규 카드 `Hard` 평점 시 단기 학습 대기 시간 (기본 12시간).
  final Duration hardLearningStep;
}
