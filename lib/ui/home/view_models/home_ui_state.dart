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

/// 12주 학습 잔디 히트맵의 단일 날짜 셀 모델입니다.
@immutable
final class StudyHeatmapDay {
  /// [StudyHeatmapDay] 인스턴스를 생성합니다.
  const StudyHeatmapDay({
    required this.date,
    required this.dateKey,
    required this.vocabCount,
    required this.grammarCount,
    required this.heatmapLevel,
    required this.isToday,
    required this.isFuture,
  });

  /// 해당 셀의 로컬 날짜.
  final DateTime date;

  /// `YYYY-MM-DD` 형식의 일자 키.
  final String dateKey;

  /// 해당 날짜에 학습한 단어 수.
  final int vocabCount;

  /// 해당 날짜에 풀이한 구문 문장 수.
  final int grammarCount;

  /// 히트맵 5단계 강도 (0: 미학습, 1: 1~19점, 2: 20~39점, 3: 40~59점, 4: 60점+).
  final int heatmapLevel;

  /// 오늘 날짜 셀인지 여부.
  final bool isToday;

  /// 이번 주에서 아직 도래하지 않은 미래 날짜인지 여부 (빈 공간으로 처리).
  final bool isFuture;

  /// 단어 1점 + 구문 4점 기준 일일 활동 점수.
  int get activityScore => vocabCount + (grammarCount * 4);
}

/// 홈 대시보드 화면이 렌더링하는 불변 상태 스냅샷입니다.
@immutable
final class HomeUiState {
  /// [HomeUiState] 인스턴스를 생성합니다.
  const HomeUiState({
    required this.dueReviewCount,
    required this.recommendedSentenceCount,
    required this.levelSummaries,
    required this.todayVocabCount,
    required this.todayGrammarCount,
    required this.currentStreakDays,
    required this.heatmapDays,
  });

  /// 현재 시각 기준 FSRS 복습 기한이 도래한 단어 수.
  final int dueReviewCount;

  /// Track 2에서 학습 가능한 추천 구문 수.
  final int recommendedSentenceCount;

  /// 초등 / 중·고 공통 / 고교 선택 순의 수준별 진도 요약 목록.
  final List<LevelProgressSummary> levelSummaries;

  /// 오늘 학습한 단어 수 (일일 1세트 기준: 20개).
  final int todayVocabCount;

  /// 오늘 풀이한 구문 문장 수 (일일 1세트 기준: 5문장).
  final int todayGrammarCount;

  /// 연속 학습일 수 (오늘 미학습 상태여도 어제까지 이어진 연속일을 유지해 표시).
  final int currentStreakDays;

  /// 월요일 시작 기준 최근 12주(84칸) 학습 잔디 셀 목록.
  final List<StudyHeatmapDay> heatmapDays;

  /// 오늘의 통합 활동 점수 (`단어 1점 + 구문 4점`).
  int get todayActivityScore => todayVocabCount + (todayGrammarCount * 4);

  /// 오늘 1세트(단어 20개 또는 구문 5문장 환산 20점 이상) 목표를 달성했는지 여부.
  bool get hasMetDailyGoal => todayActivityScore >= 20;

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
