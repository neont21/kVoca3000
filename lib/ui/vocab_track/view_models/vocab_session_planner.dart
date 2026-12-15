import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/domain/use_cases/fsrs_config.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_quiz_option_builder.dart';

/// Track 1 학습 세션에 출제할 단어·진도 후보와 통계 집계 결과입니다.
@immutable
final class VocabSessionPlan {
  /// [VocabSessionPlan] 인스턴스를 생성합니다.
  const VocabSessionPlan({
    required this.entries,
    required this.wrongWordCount,
    required this.excludedWordCount,
    required this.remainingUnstudiedCount,
  });

  /// 출제 순서대로 정렬된 `(Word, StudyProgress)` 목록.
  final List<(Word, StudyProgress)> entries;

  /// 선택된 수준 범위 내 미해결 오답 단어 수.
  final int wrongWordCount;

  /// 선택된 수준 범위 내 숨김(`isExcluded == true`) 처리된 단어 수.
  final int excludedWordCount;

  /// 이번 세션에 배정된 신규 단어를 제외한 남은 미학습 단어 수.
  final int remainingUnstudiedCount;
}

/// 선택된 어휘 풀과 FSRS 진도 맵으로부터 Track 1 학습 큐를 산출하는 순수 플래너입니다.
abstract final class VocabSessionPlanner {
  /// 복습 도래·미학습·오답·자유 복습 규칙에 따라 이번 세션의 [VocabSessionPlan]을 생성합니다.
  static VocabSessionPlan buildPlan({
    required List<Word> words,
    required Map<String, StudyProgress> progressMap,
    required FsrsConfig config,
    required DateTime utcNow,
    required bool onlyWrongWords,
    required bool hideMasteredWords,
    required bool allowFreeReview,
    math.Random? random,
  }) {
    final dueEntries = <(Word, StudyProgress)>[];
    final unstudiedWords = <Word>[];
    final upcomingStudiedEntries = <(Word, StudyProgress)>[];
    final wrongEntries = <(Word, StudyProgress)>[];
    var totalUnstudiedCount = 0;
    var excludedWordCount = 0;

    for (final word in words) {
      final existingProgress = progressMap[word.id];
      if (existingProgress != null && existingProgress.isExcluded) {
        excludedWordCount += 1;
        if (hideMasteredWords) {
          continue;
        }
      }
      if (existingProgress != null &&
          VocabQuizOptionBuilder.isWrongProgress(existingProgress)) {
        wrongEntries.add((word, existingProgress));
      }
      if (onlyWrongWords) {
        continue;
      }
      if (existingProgress == null) {
        totalUnstudiedCount += 1;
        unstudiedWords.add(word);
      } else if (!existingProgress.dueAt.isAfter(utcNow)) {
        dueEntries.add((word, existingProgress));
      } else {
        upcomingStudiedEntries.add((word, existingProgress));
      }
    }

    final plannedEntries = <(Word, StudyProgress)>[];
    var newWordAssignedCount = 0;

    if (onlyWrongWords) {
      wrongEntries.sort((first, second) {
        final lapseDiff = second.$2.lapses.compareTo(first.$2.lapses);
        if (lapseDiff != 0) {
          return lapseDiff;
        }
        return first.$2.dueAt.compareTo(second.$2.dueAt);
      });
      plannedEntries.addAll(wrongEntries.take(config.dailyReviewLimit));
    } else {
      dueEntries.sort(
        (first, second) => first.$2.dueAt.compareTo(second.$2.dueAt),
      );
      plannedEntries.addAll(dueEntries.take(config.dailyReviewLimit));

      // 선택된 수준 범위의 신규 미학습 단어를 무작위 셔플해 출제합니다.
      unstudiedWords.shuffle(random ?? math.Random());
      final selectedNewWords = unstudiedWords.take(config.dailyNewWordLimit);
      for (final word in selectedNewWords) {
        plannedEntries.add((
          word,
          StudyProgress.initial(wordId: word.id, now: utcNow),
        ));
        newWordAssignedCount += 1;
      }

      // 복습 도래·미학습 단어가 모두 비었고 추가 학습을 요청한 경우
      // 복습 예정일이 가장 가까운 단어들을 자유 복습 배치로 제공합니다.
      if (plannedEntries.isEmpty &&
          allowFreeReview &&
          upcomingStudiedEntries.isNotEmpty) {
        upcomingStudiedEntries.sort(
          (first, second) => first.$2.dueAt.compareTo(second.$2.dueAt),
        );
        plannedEntries.addAll(
          upcomingStudiedEntries.take(config.dailyNewWordLimit),
        );
      }
    }

    return VocabSessionPlan(
      entries: List<(Word, StudyProgress)>.unmodifiable(plannedEntries),
      wrongWordCount: wrongEntries.length,
      excludedWordCount: excludedWordCount,
      remainingUnstudiedCount: math.max(
        0,
        totalUnstudiedCount - newWordAssignedCount,
      ),
    );
  }
}
