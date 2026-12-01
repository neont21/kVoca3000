import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// 단일 어휘 수준([WordLevel])의 학습 진도 집계 모델입니다.
@immutable
final class LevelProgressSummary {
  /// [LevelProgressSummary] 인스턴스를 생성합니다.
  const LevelProgressSummary({
    required this.level,
    required this.totalWords,
    required this.studiedWords,
  });

  /// 어휘 권장 수준.
  final WordLevel level;

  /// 해당 수준에 등록된 전체 단어 수.
  final int totalWords;

  /// 1회 이상 학습(`repetitions > 0`)을 완료한 단어 수.
  final int studiedWords;

  /// 진도율 (0.0 ~ 1.0). 전체 단어가 0개이면 0.0을 반환합니다.
  double get progressRatio =>
      totalWords == 0 ? 0.0 : (studiedWords / totalWords).clamp(0.0, 1.0);
}

/// 홈 대시보드 화면이 렌더링하는 불변 상태 스냅샷입니다.
@immutable
final class HomeUiState {
  /// [HomeUiState] 인스턴스를 생성합니다.
  const HomeUiState({
    required this.dueReviewCount,
    required this.recommendedSentenceCount,
    required this.levelSummaries,
  });

  /// 현재 시각 기준 FSRS 복습 기한이 도래한 단어 수.
  final int dueReviewCount;

  /// Track 2에서 학습 가능한 추천 구문 수.
  final int recommendedSentenceCount;

  /// 초등 / 중·고 공통 / 고교 선택 순의 수준별 진도 요약 목록.
  final List<LevelProgressSummary> levelSummaries;

  /// 전체 누적 학습 완료 단어 수.
  int get totalStudiedWords => levelSummaries.fold<int>(
    0,
    (accumulator, summary) => accumulator + summary.studiedWords,
  );

  /// 전체 등록 단어 수.
  int get totalWords => levelSummaries.fold<int>(
    0,
    (accumulator, summary) => accumulator + summary.totalWords,
  );
}
