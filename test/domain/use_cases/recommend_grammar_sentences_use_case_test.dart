import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/use_cases/recommend_grammar_sentences_use_case.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:mocktail/mocktail.dart';

final class _MockGrammarRepository extends Mock implements GrammarRepository {}

final class _MockStudyProgressRepository extends Mock
    implements StudyProgressRepository {}

void main() {
  late _MockGrammarRepository grammarRepository;
  late _MockStudyProgressRepository progressRepository;
  late RecommendGrammarSentencesUseCase useCase;

  setUp(() {
    grammarRepository = _MockGrammarRepository();
    progressRepository = _MockStudyProgressRepository();
    useCase = RecommendGrammarSentencesUseCase(
      grammarRepository: grammarRepository,
      studyProgressRepository: progressRepository,
    );
  });

  group('RecommendGrammarSentencesUseCase', () {
    test('Track 1 오답 단어 포함 문장을 일반 문장보다 최상위에 추천한다', () async {
      final now = DateTime.utc(2026, 12, 1, 9);
      const sentenceWithUnstudied = GrammarSentence(
        id: 's_0001',
        englishText: 'Birds fly.',
        koreanTranslation: '새가 난다.',
        grammarCategory: GrammarCategory.sentencePatternsAndVoice,
        curriculumFormId: 10,
        curriculumFormName: 'Sentence Patterns',
        recommendedSchoolLevel: SchoolLevel.elementary,
        linkedWordIds: <String>['w_0100'],
      );
      const sentenceWithWeakWord = GrammarSentence(
        id: 's_0002',
        englishText: 'Act now.',
        koreanTranslation: '지금 행동하라.',
        grammarCategory: GrammarCategory.sentencePatternsAndVoice,
        curriculumFormId: 10,
        curriculumFormName: 'Sentence Patterns',
        recommendedSchoolLevel: SchoolLevel.elementary,
        linkedWordIds: <String>['w_0012'],
      );

      when(() => progressRepository.getAllProgressMap()).thenAnswer(
        (_) async => Result.ok(<String, StudyProgress>{
          'w_0012': StudyProgress(
            wordId: 'w_0012',
            stability: 1.2,
            difficulty: 7.0,
            elapsedDays: 1,
            scheduledDays: 1,
            repetitions: 2,
            lapses: 1,
            state: FsrsState.relearning,
            dueAt: now,
            lastReviewedAt: now,
            updatedAt: now,
          ),
        }),
      );
      when(
        () => grammarRepository.getSentencesByCategories(const {}),
      ).thenAnswer(
        (_) async => const Result.ok(<GrammarSentence>[
          sentenceWithUnstudied,
          sentenceWithWeakWord,
        ]),
      );
      when(() => grammarRepository.getAllAttemptsBySentenceId()).thenAnswer(
        (_) async => const Result.ok(<String, GrammarAttempt>{}),
      );

      final result = await useCase.execute();
      final recommended = switch (result) {
        Ok(:final value) => value,
        Error(:final error) => fail('추천 실행 실패: $error'),
      };

      expect(recommended, hasLength(2));
      expect(recommended.first.sentence.id, 's_0002');
      expect(recommended.first.matchedWeakWordIds, <String>['w_0012']);
      expect(
        recommended.first.priorityScore,
        greaterThan(recommended.last.priorityScore),
      );
    });

    test('하위 Repository가 Error를 반환하면 switch 분기를 통해 Error를 그대로 전파한다', () async {
      when(() => progressRepository.getAllProgressMap()).thenAnswer(
        (_) async => Result.error(Exception('DB 조회 오류')),
      );

      final result = await useCase.execute();
      final isError = switch (result) {
        Ok() => false,
        Error(:final error) => error.toString().contains('DB 조회 오류'),
      };

      expect(isError, isTrue);
    });
  });
}
