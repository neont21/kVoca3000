import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_activity.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_view_model.dart';
import 'package:k_voca_3000/utils/result.dart';

void main() {
  Future<void> seedSampleBundle(db.AppDatabase database) async {
    final localService = ContentSyncLocalService(
      contentSyncDao: database.contentSyncDao,
    );
    await localService.applyBundle(
      manifest: BundleManifest(
        bundleId: 'k_voca_3000_test',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 1),
        wordCount: 3,
        sentenceCount: 1,
        sha256: 'test-sha256',
      ),
      words: const <Word>[
        Word(
          id: 'w_0001',
          headword: 'apple',
          level: WordLevel.elementary,
          senses: <WordSense>[
            WordSense(partOfSpeech: 'noun', koreanMeaning: '사과'),
          ],
        ),
        Word(
          id: 'w_0002',
          headword: 'book',
          level: WordLevel.elementary,
          senses: <WordSense>[
            WordSense(partOfSpeech: 'noun', koreanMeaning: '책'),
          ],
        ),
        Word(
          id: 'w_0003',
          headword: 'policy',
          level: WordLevel.highSchool,
          senses: <WordSense>[
            WordSense(partOfSpeech: 'noun', koreanMeaning: '정책'),
          ],
        ),
      ],
      sentences: const <GrammarSentence>[
        GrammarSentence(
          id: 's_0001',
          englishText: 'She reads a book.',
          koreanTranslation: '그녀는 책을 읽는다.',
          grammarCategory: GrammarCategory.tensesAndModals,
          curriculumFormId: 1,
          curriculumFormName: 'Simple Present',
          recommendedSchoolLevel: SchoolLevel.middle,
          linkedWordIds: <String>['w_0002'],
          chunks: <ChunkToken>[
            ChunkToken(
              startIndex: 0,
              endIndex: 3,
              role: ChunkRole.subject,
              label: 'S',
            ),
            ChunkToken(
              startIndex: 4,
              endIndex: 9,
              role: ChunkRole.verb,
              label: 'V',
            ),
            ChunkToken(
              startIndex: 10,
              endIndex: 16,
              role: ChunkRole.object,
              label: 'O',
            ),
          ],
          scrambleTokens: <String>['She', 'reads', 'a book.'],
        ),
      ],
    );
  }

  test('Track 1 세션 진행 중 수준 필터는 잠기고 확실한 단어 숨기기는 프로그레스바를 유지하며 옵션·일일 기록을 영속화한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);
    await seedSampleBundle(testDatabase);

    final firstContainer = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(firstContainer.dispose);

    final initialState = await firstContainer.read(
      vocabTrackViewModelProvider.future,
    );
    expect(initialState.isSessionInProgress, isFalse);
    expect(initialState.selectedLevels, WordLevel.values.toSet());

    // 1. 세션 시작 전에는 수준 필터 변경 가능 및 영속화
    final notifier = firstContainer.read(vocabTrackViewModelProvider.notifier);
    await notifier.toggleLevelFilter(WordLevel.highSchool);
    final filteredState = firstContainer
        .read(vocabTrackViewModelProvider)
        .requireValue;
    expect(
      filteredState.selectedLevels,
      const <WordLevel>{WordLevel.elementary, WordLevel.common},
    );
    expect(filteredState.queue.length, 2);

    // 2. 첫 카드를 평가하면 세션 진행 중 상태가 되고, 일일 단어 학습 기록 +1 누적
    notifier.revealAnswer();
    await notifier.submitRating(ReviewRating.good);

    final midSessionState = firstContainer
        .read(vocabTrackViewModelProvider)
        .requireValue;
    expect(midSessionState.completedCount, 1);
    expect(midSessionState.currentIndex, 1);
    expect(midSessionState.isSessionInProgress, isTrue);

    // 3. 세션 진행 중 수준 필터 변경 시도는 무시되어야 함 (방식 A)
    await notifier.toggleLevelFilter(WordLevel.highSchool);
    final afterLockedAttempt = firstContainer
        .read(vocabTrackViewModelProvider)
        .requireValue;
    expect(
      afterLockedAttempt.selectedLevels,
      const <WordLevel>{WordLevel.elementary, WordLevel.common},
    );
    expect(afterLockedAttempt.currentIndex, 1);
    expect(afterLockedAttempt.completedCount, 1);

    // 4. 세션 진행 중 '확실한 단어 숨기기' 토글 시 큐·프로그레스바 유지 + 옵션만 즉시 반영
    await notifier.toggleHideMasteredWords();
    final afterHideToggle = firstContainer
        .read(vocabTrackViewModelProvider)
        .requireValue;
    expect(afterHideToggle.hideMasteredWords, isTrue);
    expect(afterHideToggle.currentIndex, 1);
    expect(afterHideToggle.completedCount, 1);
    expect(afterHideToggle.queue.length, 2);

    // 5. 새 컨테이너(앱 재시작 시뮬레이션)에서 저장된 옵션이 복원되고 일일 기록이 유지됨
    final secondContainer = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(secondContainer.dispose);

    final restoredState = await secondContainer.read(
      vocabTrackViewModelProvider.future,
    );
    expect(
      restoredState.selectedLevels,
      const <WordLevel>{WordLevel.elementary, WordLevel.common},
    );
    expect(restoredState.hideMasteredWords, isTrue);

    final todayKey = DailyStudyLog.formatDateKey(DateTime.now());
    final logsResult = await secondContainer
        .read(userActivityRepositoryProvider)
        .getDailyLogsSince('2020-01-01');
    switch (logsResult) {
      case Ok(:final value):
        expect(value[todayKey]?.vocabCount, 1);
      case Error(:final error):
        fail('일별 로그 조회 실패: $error');
    }
  });

  test('Track 2 문법 카테고리 필터가 영속화되고 퀴즈 제출 시 일일 구문 학습 기록이 누적된다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);
    await seedSampleBundle(testDatabase);

    final firstContainer = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(firstContainer.dispose);

    await firstContainer.read(grammarTrackViewModelProvider.future);
    final grammarNotifier = firstContainer.read(
      grammarTrackViewModelProvider.notifier,
    );

    // 1. 카테고리 필터 적용 및 영속화
    await grammarNotifier.applyCategories(const <GrammarCategory>{
      GrammarCategory.tensesAndModals,
    });

    // 2. 단어 하나 선택 후 제출 -> 일일 구문 학습량 +1
    grammarNotifier.selectBrush(ChunkHighlightBucket.subject);
    grammarNotifier.toggleWordAssignment(0);
    await grammarNotifier.submitChunkingQuiz();

    // 3. 새 컨테이너에서 선택 카테고리 복원 및 일일 구문 기록 검증
    final secondContainer = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(secondContainer.dispose);

    final restoredGrammar = await secondContainer.read(
      grammarTrackViewModelProvider.future,
    );
    expect(
      restoredGrammar.selectedCategories,
      const <GrammarCategory>{GrammarCategory.tensesAndModals},
    );

    final todayKey = DailyStudyLog.formatDateKey(DateTime.now());
    final logsResult = await secondContainer
        .read(userActivityRepositoryProvider)
        .getDailyLogsSince('2020-01-01');
    switch (logsResult) {
      case Ok(:final value):
        expect(value[todayKey]?.grammarCount, 1);
      case Error(:final error):
        fail('일별 로그 조회 실패: $error');
    }
  });
}
