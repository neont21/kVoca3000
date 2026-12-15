import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/repositories/bookmark/bookmark_repository.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository.dart';
import 'package:k_voca_3000/data/repositories/user_activity/user_activity_repository.dart';
import 'package:k_voca_3000/data/repositories/vocab/vocab_repository.dart';
import 'package:k_voca_3000/data/services/local/tts_service.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_quiz_option_builder.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:mocktail/mocktail.dart';

final class _MockVocabRepository extends Mock implements VocabRepository {}

final class _MockStudyProgressRepository extends Mock
    implements StudyProgressRepository {}

final class _MockGrammarRepository extends Mock implements GrammarRepository {}

final class _MockUserActivityRepository extends Mock
    implements UserActivityRepository {}

final class _MockBookmarkRepository extends Mock
    implements BookmarkRepository {}

final class _FakeTtsService implements TtsService {
  @override
  Future<bool> checkAvailability() async => false;

  @override
  Future<void> speak(String text) async {}

  @override
  Future<void> stop() async {}

  @override
  Future<void> dispose() async {}
}

void main() {
  final baseTime = DateTime.utc(2026, 12, 15, 1, 0);
  final sampleWords = List<Word>.generate(
    5,
    (index) => Word(
      id: 'w_$index',
      headword: 'word$index',
      level: WordLevel.elementary,
      senses: <WordSense>[
        WordSense(partOfSpeech: 'noun', koreanMeaning: '뜻$index'),
      ],
    ),
  );

  setUpAll(() {
    registerFallbackValue(StudyProgress.initial(wordId: 'w_0', now: baseTime));
    registerFallbackValue(<WordLevel>{WordLevel.elementary});
  });

  group('VocabTrackViewModel 재진입 가드 및 선지 빌더 (#17)', () {
    test('비동기 저장 중 submitRating이 중복 호출되면 1회만 저장되고 카드 1장만 진행된다', () async {
      final vocabRepository = _MockVocabRepository();
      final progressRepository = _MockStudyProgressRepository();
      final grammarRepository = _MockGrammarRepository();
      final activityRepository = _MockUserActivityRepository();

      final saveStarted = Completer<void>();
      final releaseSave = Completer<void>();
      var saveCallCount = 0;

      when(() => vocabRepository.getWordsByLevels(any())).thenAnswer(
        (_) async => Result.ok(sampleWords),
      );
      when(() => progressRepository.getAllProgressMap()).thenAnswer(
        (_) async => const Result.ok(<String, StudyProgress>{}),
      );
      when(() => progressRepository.saveProgress(any())).thenAnswer((_) async {
        saveCallCount += 1;
        if (!saveStarted.isCompleted) {
          saveStarted.complete();
        }
        await releaseSave.future;
        return const Result.ok(null);
      });
      when(() => activityRepository.getPreferences()).thenAnswer(
        (_) async => Result.ok(UserPreferences.defaults(now: baseTime)),
      );
      when(
        () => activityRepository.recordStudyActivity(
          studiedAt: any(named: 'studiedAt'),
          vocabDelta: any(named: 'vocabDelta'),
          grammarDelta: any(named: 'grammarDelta'),
        ),
      ).thenAnswer((_) async => const Result.ok(null));

      final container = ProviderContainer(
        overrides: [
          vocabRepositoryProvider.overrideWithValue(vocabRepository),
          studyProgressRepositoryProvider.overrideWithValue(progressRepository),
          grammarRepositoryProvider.overrideWithValue(grammarRepository),
          userActivityRepositoryProvider.overrideWithValue(activityRepository),
          bookmarkRepositoryProvider.overrideWithValue(
            _MockBookmarkRepository(),
          ),
          ttsServiceProvider.overrideWithValue(_FakeTtsService()),
        ],
      );
      addTearDown(container.dispose);

      final initialState = await container.read(
        vocabTrackViewModelProvider.future,
      );
      expect(initialState.currentIndex, 0);

      final notifier = container.read(vocabTrackViewModelProvider.notifier);
      final firstSubmit = notifier.submitRating(ReviewRating.good);
      await saveStarted.future;

      // 첫 저장이 끝나기 전에 연타로 들어온 중복 제출은 무시되어야 함
      final duplicateSubmit = notifier.submitRating(ReviewRating.easy);
      releaseSave.complete();
      await Future.wait<void>(<Future<void>>[firstSubmit, duplicateSubmit]);

      expect(saveCallCount, 1);
      final updatedState = container.read(vocabTrackViewModelProvider).value!;
      expect(updatedState.currentIndex, 1);
      expect(updatedState.completedCount, 1);
    });

    test('VocabQuizOptionBuilder.buildOptions는 중복 없는 4지선다와 정답 1개를 생성한다', () {
      final targetCard = VocabStudyCard(
        word: sampleWords.first,
        progress: StudyProgress.initial(
          wordId: sampleWords.first.id,
          now: baseTime,
        ),
      );

      final options = VocabQuizOptionBuilder.buildOptions(
        card: targetCard,
        wordPool: sampleWords,
        seedOffset: 0,
      );

      expect(options, hasLength(4));
      expect(options.where((option) => option.isCorrect), hasLength(1));
      expect(options.map((option) => option.label).toSet(), hasLength(4));
    });
  });
}
