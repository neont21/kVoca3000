import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/core/ui/pronunciation_button.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_flashcard.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  final sampleCard = VocabStudyCard(
    word: const Word(
      id: 'w_apple',
      headword: 'apple',
      level: WordLevel.elementary,
      phoneticIpa: '/ˈæp.əl/',
      senses: <WordSense>[
        WordSense(partOfSpeech: '명사', koreanMeaning: '사과'),
      ],
    ),
    progress: StudyProgress.initial(
      wordId: 'w_apple',
      now: DateTime.utc(2026, 12, 6),
    ),
    exampleSentence: const GrammarSentence(
      id: 's_1',
      curriculumFormId: 1,
      curriculumFormName: '문장 5형식',
      grammarCategory: GrammarCategory.sentencePatternsAndVoice,
      recommendedSchoolLevel: SchoolLevel.elementary,
      englishText: 'I eat an apple every day.',
      koreanTranslation: '나는 매일 사과를 먹는다.',
      chunks: <ChunkToken>[],
    ),
  );

  group('PronunciationButton & TTS UI integration', () {
    testWidgets('PronunciationButton은 48dp 터치 타깃을 만족하고 탭 시 콜백을 호출한다', (
      tester,
    ) async {
      var tapped = false;

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Center(
              child: PronunciationButton(
                onPressed: () => tapped = true,
                semanticLabel: 'apple 발음 듣기',
              ),
            ),
          ),
        ),
      );

      final buttonFinder = find.byType(PronunciationButton);
      final size = tester.getSize(buttonFinder);
      expect(size.width, greaterThanOrEqualTo(AppDimensions.minTouchTargetSize));
      expect(
        size.height,
        greaterThanOrEqualTo(AppDimensions.minTouchTargetSize),
      );

      await tester.tap(buttonFinder);
      expect(tapped, isTrue);
    });

    testWidgets('TTS 미지원(onSpeakText == null)일 때는 발음 버튼 자체가 표시되지 않는다', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: VocabFlashcard(
                card: sampleCard,
                isRevealed: true,
                onReveal: () {},
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PronunciationButton), findsNothing);
    });

    testWidgets('TTS 지원 시 표제어와 예문 발음 버튼이 각각 정확한 영어 텍스트를 전달한다', (
      tester,
    ) async {
      final spokenTexts = <String>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SingleChildScrollView(
              child: VocabFlashcard(
                card: sampleCard,
                isRevealed: true,
                onReveal: () {},
                onSpeakText: spokenTexts.add,
              ),
            ),
          ),
        ),
      );

      expect(find.byType(PronunciationButton), findsNWidgets(2));

      await tester.tap(find.byTooltip('apple 발음 듣기'));
      await tester.tap(find.byTooltip('예문 발음 듣기'));

      expect(spokenTexts, <String>['apple', 'I eat an apple every day.']);
    });
  });
}
