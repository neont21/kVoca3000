import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';

/// 수준별 어휘 목록에서 각 단어의 현재 이해도 단계를 나타냅니다.
enum WordMasteryStatus {
  /// 아직 한 번도 학습하지 않은 단어.
  unstudied('미학습'),

  /// 가장 최근 평가가 오답(`Again`)이어서 재학습 대기 중인 단어.
  wrong('오답'),

  /// 1회 이상 학습해 FSRS 복습 주기 안에 있는 단어.
  learning('학습 중'),

  /// `확실함`으로 표시해 완전 숙지(숨김 대상) 처리된 단어.
  mastered('확실함');

  const WordMasteryStatus(this.displayLabel);

  /// 화면 배지 및 필터 칩에 표시할 한국어 라벨.
  final String displayLabel;
}

/// 수준별 어휘 목록의 단일 단어 카드 데이터 모델입니다.
@immutable
final class VocabListItem {
  /// [VocabListItem] 인스턴스를 생성합니다.
  const VocabListItem({required this.word, required this.progress});

  /// 기본 어휘 엔티티.
  final Word word;

  /// 해당 단어의 현재 FSRS-5 학습 진도 (미학습 시 `null`).
  final StudyProgress? progress;

  /// 현재 FSRS 진도 기준 이해도 단계를 계산합니다.
  WordMasteryStatus get masteryStatus {
    final currentProgress = progress;
    if (currentProgress == null || currentProgress.repetitions == 0) {
      return WordMasteryStatus.unstudied;
    }
    if (currentProgress.isExcluded) {
      return WordMasteryStatus.mastered;
    }
    final isWrong =
        currentProgress.state == FsrsState.relearning ||
        (currentProgress.state == FsrsState.learning &&
            currentProgress.lapses > 0);
    if (isWrong) {
      return WordMasteryStatus.wrong;
    }
    return WordMasteryStatus.learning;
  }

  /// 목록 카드에 표시할 대표 한국어 뜻 요약 문자열 (상위 2개 뜻 결합).
  String get primaryMeaningSummary {
    if (word.senses.isEmpty) {
      return word.headword;
    }
    return word.senses
        .take(2)
        .map((sense) => sense.koreanMeaning)
        .join(' · ');
  }
}

/// 수준별 어휘 목록 화면의 불변 상태 스냅샷입니다.
@immutable
final class VocabListUiState {
  /// [VocabListUiState] 인스턴스를 생성합니다.
  const VocabListUiState({
    required this.level,
    required this.allItems,
    required this.searchQuery,
    required this.statusFilter,
  });

  /// 현재 탐색 중인 어휘 권장 수준.
  final WordLevel level;

  /// 알파벳 사전순으로 정렬된 해당 수준의 전체 어휘 목록.
  final List<VocabListItem> allItems;

  /// 영단어 또는 한국어 뜻 검색어.
  final String searchQuery;

  /// 선택된 이해도 상태 필터 (`null`이면 전체 표시).
  final WordMasteryStatus? statusFilter;

  /// 이해도 상태별 단어 개수 집계 맵.
  Map<WordMasteryStatus, int> get statusCounts {
    final counts = <WordMasteryStatus, int>{
      for (final status in WordMasteryStatus.values) status: 0,
    };
    for (final item in allItems) {
      final status = item.masteryStatus;
      counts[status] = (counts[status] ?? 0) + 1;
    }
    return Map<WordMasteryStatus, int>.unmodifiable(counts);
  }

  /// 현재 검색어와 이해도 필터가 적용된 표시 대상 어휘 목록.
  List<VocabListItem> get filteredItems {
    final normalizedQuery = searchQuery.trim().toLowerCase();
    return allItems
        .where((item) {
          if (statusFilter != null && item.masteryStatus != statusFilter) {
            return false;
          }
          if (normalizedQuery.isEmpty) {
            return true;
          }
          if (item.word.headword.toLowerCase().contains(normalizedQuery)) {
            return true;
          }
          return item.word.senses.any(
            (sense) =>
                sense.koreanMeaning.toLowerCase().contains(normalizedQuery),
          );
        })
        .toList(growable: false);
  }

  /// 변경된 필드만 반영한 새 불변 스냅샷을 생성합니다.
  VocabListUiState copyWith({
    List<VocabListItem>? allItems,
    String? searchQuery,
    WordMasteryStatus? statusFilter,
    bool clearStatusFilter = false,
  }) {
    return VocabListUiState(
      level: level,
      allItems: allItems ?? this.allItems,
      searchQuery: searchQuery ?? this.searchQuery,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
    );
  }
}
