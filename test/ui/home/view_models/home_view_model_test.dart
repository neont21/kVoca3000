import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/repositories/vocab/vocab_repository.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/home/view_models/home_view_model.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:mocktail/mocktail.dart';

final class _MockContentSyncRepository extends Mock
    implements ContentSyncRepository {}

final class _MockVocabRepository extends Mock implements VocabRepository {}

final class _MockStudyProgressRepository extends Mock
    implements StudyProgressRepository {}

final class _MockGrammarRepository extends Mock implements GrammarRepository {}

void main() {
  late _MockContentSyncRepository syncRepository;
  late _MockVocabRepository vocabRepository;
  late _MockStudyProgressRepository progressRepository;
  late _MockGrammarRepository grammarRepository;

  setUp(() {
    syncRepository = _MockContentSyncRepository();
    vocabRepository = _MockVocabRepository();
    progressRepository = _MockStudyProgressRepository();
    grammarRepository = _MockGrammarRepository();
  });

  test('HomeViewModel이 수준별 진도, 복습 도래 수, 추천 구문 수를 정확히 집계한다', () async {
    final now = DateTime.utc(2026, 12, 1, 9);
    final studiedProgress = StudyProgress(
      wordId: 'w_0012',
      stability: 3.0,
      difficulty: 4.5,
      elapsedDays: 0,
      scheduledDays: 3,
      repetitions: 1,
      lapses: 0,
      state: FsrsState.review,
      dueAt: now,
      lastReviewedAt: now,
      updatedAt: now,
    );

    when(
      () => syncRepository.seedFromAssetsIfNeeded(),
    ).thenAnswer((_) async => const Result.ok(false));
    when(() => vocabRepository.getWordsByLevels(WordLevel.values.toSet()))
        .thenAnswer(
          (_) async => const Result.ok(<Word>[
            Word(id: 'w_0012', headword: 'act', level: WordLevel.elementary),
            Word(id: 'w_0500', headword: 'compose', level: WordLevel.highSchool),
          ]),
        );
    when(() => progressRepository.getAllProgressMap()).thenAnswer(
      (_) async => Result.ok(<String, StudyProgress>{'w_0012': studiedProgress}),
    );
    when(() => progressRepository.watchAllProgressMap()).thenAnswer(
      (_) => Stream<Map<String, StudyProgress>>.value(<String, StudyProgress>{
        'w_0012': studiedProgress,
      }),
    );
    when(
      () => progressRepository.getDueProgress(asOf: any(named: 'asOf')),
    ).thenAnswer((_) async => Result.ok(<StudyProgress>[studiedProgress]));
    when(() => grammarRepository.getSentencesByCategories(const {})).thenAnswer(
      (_) async => const Result.ok(<GrammarSentence>[
        GrammarSentence(
          id: 's_0001',
          englishText: 'Act now.',
          koreanTranslation: '지금 행동하라.',
          grammarCategory: GrammarCategory.sentencePatternsAndVoice,
          curriculumFormId: 10,
          curriculumFormName: 'Sentence Patterns',
          recommendedSchoolLevel: SchoolLevel.elementary,
          linkedWordIds: <String>['w_0012'],
          chunks: <ChunkToken>[
            ChunkToken(
              startIndex: 0,
              endIndex: 3,
              role: ChunkRole.verb,
              label: 'V',
            ),
          ],
        ),
        GrammarSentence(
          id: 's_0002',
          englishText: 'Act carefully.',
          koreanTranslation: '신중히 행동하라.',
          grammarCategory: GrammarCategory.sentencePatternsAndVoice,
          curriculumFormId: 10,
          curriculumFormName: 'Sentence Patterns',
          recommendedSchoolLevel: SchoolLevel.elementary,
          linkedWordIds: <String>['w_0012'],
        ),
      ]),
    );
    when(
      () => grammarRepository.getAllAttemptsBySentenceId(),
    ).thenAnswer((_) async => const Result.ok(<String, GrammarAttempt>{}));

    final container = ProviderContainer(
      overrides: [
        contentSyncRepositoryProvider.overrideWithValue(syncRepository),
        vocabRepositoryProvider.overrideWithValue(vocabRepository),
        studyProgressRepositoryProvider.overrideWithValue(progressRepository),
        grammarRepositoryProvider.overrideWithValue(grammarRepository),
      ],
    );
    addTearDown(container.dispose);

    final state = await container.read(homeViewModelProvider.future);

    expect(state.dueReviewCount, 1);
    expect(state.recommendedSentenceCount, 1);
    expect(state.totalWords, 2);
    expect(state.totalStudiedWords, 1);
    expect(state.levelSummaries.first.level, WordLevel.elementary);
    expect(state.levelSummaries.first.progressRatio, 1.0);
  });
}
