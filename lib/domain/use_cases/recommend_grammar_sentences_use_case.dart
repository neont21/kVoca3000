import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:flutter/foundation.dart';

/// Track 1 학습 이력과 조인되어 우선순위가 산정된 Track 2 추천 문장 모델입니다.
@immutable
final class RecommendedGrammarSentence {
  /// [RecommendedGrammarSentence] 인스턴스를 생성합니다.
  const RecommendedGrammarSentence({
    required this.sentence,
    required this.priorityScore,
    required this.matchedWeakWordIds,
    required this.matchedStudiedWordIds,
    required this.isUnattempted,
    required this.isMastered,
    required this.wrongCount,
  });

  /// 추천 대상 구문 문장.
  final GrammarSentence sentence;

  /// Track 1 연계 및 Track 2 오답·미풀이 가중치를 합산한 우선순위 점수.
  final double priorityScore;

  /// 이 문장에 포함된 Track 1 오답 이력(`lapses > 0`) 단어 ID 목록.
  final List<String> matchedWeakWordIds;

  /// 이 문장에 포함된 Track 1 학습 완료(`repetitions > 0 && lapses == 0`) 단어 ID 목록.
  final List<String> matchedStudiedWordIds;

  /// Track 2에서 아직 한 번도 풀이하지 않은 문장인지 여부.
  final bool isUnattempted;

  /// Track 2에서 가장 최근 풀이를 정답으로 완료했는지 여부.
  final bool isMastered;

  /// Track 2에서 이 문장을 틀린 누적 오답 횟수.
  final int wrongCount;
}

/// Track 1 단어 학습 기록(오답·학습 완료)을 기반으로 Track 2 구문 문장의
/// 노출 우선순위를 계산하는 UseCase입니다.
///
/// 가중치 기준:
/// - Track 1 오답 단어(`lapses > 0`) 1개 포함당 `+3.0`
/// - Track 1 학습 완료 단어(`repetitions > 0`) 1개 포함당 `+1.5`
/// - Track 2 미풀이 문장 보너스 `+2.0`
/// - Track 2 오답 이력 문장 보너스 `+2.5`
final class RecommendGrammarSentencesUseCase {
  /// Repository 인터페이스를 주입받아 [RecommendGrammarSentencesUseCase]를 생성합니다.
  const RecommendGrammarSentencesUseCase({
    required this._grammarRepository,
    required this._studyProgressRepository,
  });

  static const double _weakWordWeight = 3.0;
  static const double _studiedWordWeight = 1.5;
  static const double _unattemptedSentenceBonus = 2.0;
  static const double _wrongAttemptSentenceBonus = 2.5;
  static const double _masteredSentencePenalty = -10.0;

  final GrammarRepository _grammarRepository;
  final StudyProgressRepository _studyProgressRepository;

  /// 선택된 [categories] 범위(비어 있으면 전체)의 구문을 우선순위 순으로 반환합니다.
  Future<Result<List<RecommendedGrammarSentence>>> execute({
    Set<GrammarCategory> categories = const <GrammarCategory>{},
  }) async {
    final progressResult = await _studyProgressRepository.getAllProgressMap();
    final Map<String, StudyProgress> progressMap;
    switch (progressResult) {
      case Ok(:final value):
        progressMap = value;
      case Error(:final error, :final stackTrace):
        return Result.error(error, stackTrace);
    }

    final sentencesResult = await _grammarRepository.getSentencesByCategories(
      categories,
    );
    final List<GrammarSentence> candidateSentences;
    switch (sentencesResult) {
      case Ok(:final value):
        candidateSentences = value;
      case Error(:final error, :final stackTrace):
        return Result.error(error, stackTrace);
    }

    final attemptsResult = await _grammarRepository.getAllAttemptsBySentenceId();
    final Map<String, GrammarAttempt> attemptsMap;
    switch (attemptsResult) {
      case Ok(:final value):
        attemptsMap = value;
      case Error(:final error, :final stackTrace):
        return Result.error(error, stackTrace);
    }

    final recommendations = candidateSentences
        .map(
          (sentence) => _scoreSentence(
            sentence: sentence,
            progressMap: progressMap,
            attempt: attemptsMap[sentence.id],
          ),
        )
        .toList(growable: false)
      ..sort((first, second) {
        final scoreComparison = second.priorityScore.compareTo(
          first.priorityScore,
        );
        if (scoreComparison != 0) {
          return scoreComparison;
        }
        return first.sentence.id.compareTo(second.sentence.id);
      });

    return Result.ok(
      List<RecommendedGrammarSentence>.unmodifiable(recommendations),
    );
  }

  RecommendedGrammarSentence _scoreSentence({
    required GrammarSentence sentence,
    required Map<String, StudyProgress> progressMap,
    required GrammarAttempt? attempt,
  }) {
    final weakWordIds = <String>[];
    final studiedWordIds = <String>[];
    var score = 0.0;

    for (final wordId in sentence.linkedWordIds) {
      final progress = progressMap[wordId];
      if (progress == null) {
        continue;
      }
      if (progress.lapses > 0) {
        weakWordIds.add(wordId);
        score += _weakWordWeight;
      } else if (progress.repetitions > 0) {
        studiedWordIds.add(wordId);
        score += _studiedWordWeight;
      }
    }

    final isUnattempted = attempt == null;
    final isMastered = attempt != null && attempt.isCorrect;
    if (isUnattempted) {
      score += _unattemptedSentenceBonus;
    } else if (!attempt.isCorrect) {
      score += _wrongAttemptSentenceBonus;
    } else {
      score += _masteredSentencePenalty;
    }

    return RecommendedGrammarSentence(
      sentence: sentence,
      priorityScore: score,
      matchedWeakWordIds: List<String>.unmodifiable(weakWordIds),
      matchedStudiedWordIds: List<String>.unmodifiable(studiedWordIds),
      isUnattempted: isUnattempted,
      isMastered: isMastered,
      wrongCount: attempt?.wrongCount ?? 0,
    );
  }
}
