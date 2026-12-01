import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/chunk_mistake_explainer.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';

void main() {
  test('오답 이유 생성기가 누락·전체 오분류·쪼개기 오표기를 모두 문장 순서대로 안내한다', () {
    const sentence = GrammarSentence(
      id: 's_test',
      englishText: 'It is important to protect nature.',
      koreanTranslation: '자연을 보호하는 것은 중요하다.',
      grammarCategory: GrammarCategory.specialConstructions,
      curriculumFormId: 38,
      curriculumFormName: 'Anticipatory It',
      recommendedSchoolLevel: SchoolLevel.middle,
      chunks: <ChunkToken>[
        ChunkToken(
          startIndex: 0,
          endIndex: 2,
          role: ChunkRole.subject,
          label: '가주어',
        ),
        ChunkToken(
          startIndex: 3,
          endIndex: 5,
          role: ChunkRole.verb,
          label: 'V',
        ),
        ChunkToken(
          startIndex: 6,
          endIndex: 15,
          role: ChunkRole.complement,
          label: 'C',
        ),
        ChunkToken(
          startIndex: 16,
          endIndex: 33,
          role: ChunkRole.subject,
          label: '진주어',
        ),
      ],
    );

    const wordTokens = <QuizWordToken>[
      QuizWordToken(
        index: 0,
        text: 'It',
        expectedBucket: ChunkHighlightBucket.subject,
        chunkIndex: 0,
      ),
      QuizWordToken(
        index: 1,
        text: 'is',
        expectedBucket: ChunkHighlightBucket.verb,
        chunkIndex: 1,
      ),
      QuizWordToken(
        index: 2,
        text: 'important',
        expectedBucket: ChunkHighlightBucket.objectComplement,
        chunkIndex: 2,
      ),
      QuizWordToken(
        index: 3,
        text: 'to',
        expectedBucket: ChunkHighlightBucket.subject,
        chunkIndex: 3,
      ),
      QuizWordToken(
        index: 4,
        text: 'protect',
        expectedBucket: ChunkHighlightBucket.subject,
        chunkIndex: 3,
      ),
      QuizWordToken(
        index: 5,
        text: 'nature.',
        expectedBucket: ChunkHighlightBucket.subject,
        chunkIndex: 3,
      ),
    ];

    // It: 정답 / is: 전체 누락 / important: 전체 오분류(수식어구) / to protect nature: 쪼개기 오표기
    final explanations = explainChunkMistakes(
      sentence: sentence,
      wordTokens: wordTokens,
      assignedBuckets: const <int, ChunkHighlightBucket>{
        0: ChunkHighlightBucket.subject,
        2: ChunkHighlightBucket.modifier,
        3: ChunkHighlightBucket.subject,
        4: ChunkHighlightBucket.verb,
      },
    );

    expect(explanations.length, 3);
    expect(explanations[0].segmentText, 'is');
    expect(explanations[0].message, contains('선택하지 않았지만'));

    expect(explanations[1].segmentText, 'important');
    expect(explanations[1].message, contains('(수식어구)로 표시했지만'));

    expect(explanations[2].segmentText, 'to protect nature');
    expect(explanations[2].message, contains('쪼개지 않고'));
    expect(explanations[2].message, contains('진주어(S)'));
    expect(explanations[2].message, contains('"protect" → 동사(V)'));
    expect(explanations[2].message, contains('"nature." 미선택'));
  });
}
