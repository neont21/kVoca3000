import 'dart:math' as math;

import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';

/// Track 1 4지선다 퀴즈의 보기 목록을 생성하는 순수 헬퍼입니다.
///
/// [VocabTrackViewModel]에서 순수 도메인/선지 생성 로직을 분리하여
/// 단일 책임 원칙과 단위 테스트 용이성을 높입니다.
abstract final class VocabQuizOptionBuilder {
  /// Track 1 객관식 퀴즈의 기본 보기 개수 (4지선다).
  static const int defaultOptionCount = 4;

  /// [card]의 정답 뜻과 [wordPool]에서 추출한 오답 보기를 조합해 셔플된 보기 목록을 반환합니다.
  ///
  /// [seedOffset]을 시드에 반영해 같은 단어라도 세션 위치마다 보기 배열이 결정적으로 달라집니다.
  static List<VocabQuizOption> buildOptions({
    required VocabStudyCard card,
    required List<Word> wordPool,
    required int seedOffset,
    int optionCount = defaultOptionCount,
  }) {
    final correctLabel = formatPrimaryMeaning(card.word);
    final options = <VocabQuizOption>[
      VocabQuizOption(
        wordId: card.word.id,
        label: correctLabel,
        isCorrect: true,
      ),
    ];
    final usedLabels = <String>{correctLabel};

    final candidates = wordPool
        .where(
          (candidate) =>
              candidate.id != card.word.id && candidate.senses.isNotEmpty,
        )
        .toList();
    final random = math.Random(card.word.id.hashCode ^ (seedOffset * 31));
    candidates.shuffle(random);

    for (final distractor in candidates) {
      if (options.length >= optionCount) {
        break;
      }
      final distractorLabel = formatPrimaryMeaning(distractor);
      if (usedLabels.add(distractorLabel)) {
        options.add(
          VocabQuizOption(
            wordId: distractor.id,
            label: distractorLabel,
            isCorrect: false,
          ),
        );
      }
    }

    options.shuffle(random);
    return List<VocabQuizOption>.unmodifiable(options);
  }

  /// 단어 [word]의 대표 한국어 뜻을 최대 2개까지 ` · `로 이어 보기 라벨로 포맷합니다.
  static String formatPrimaryMeaning(Word word) {
    if (word.senses.isEmpty) {
      return word.headword;
    }
    return word.senses
        .take(2)
        .map((sense) => sense.koreanMeaning)
        .join(' · ');
  }

  /// 가장 최근 평가가 오답(`Again`)이어서 재학습 대기 중인 미해결 오답인지 판별합니다.
  ///
  /// 다시 풀어 정답(`review` 상태 복귀)으로 통과하면 오답 복습 목록에서 졸업합니다.
  static bool isWrongProgress(StudyProgress progress) {
    return progress.state == FsrsState.relearning ||
        (progress.state == FsrsState.learning && progress.lapses > 0);
  }
}
