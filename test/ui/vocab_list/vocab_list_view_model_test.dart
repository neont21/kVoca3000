import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_list/view_models/vocab_list_view_model.dart';

void main() {
  test('VocabListViewModel이 수준별 어휘를 사전순 정렬·검색·필터링하고 이해도 변경을 영구 저장한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final syncLocalService = ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    );
    await syncLocalService.applyBundle(
      manifest: BundleManifest(
        bundleId: 'k_voca_3000_test',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 2),
        wordCount: 4,
        sentenceCount: 0,
        sha256: 'test-sha256',
      ),
      words: const <Word>[
        Word(
          id: 'w_0003',
          headword: 'zebra',
          level: WordLevel.elementary,
          senses: <WordSense>[
            WordSense(partOfSpeech: 'noun', koreanMeaning: '얼룩말'),
          ],
        ),
        Word(
          id: 'w_0001',
          headword: 'apple',
          level: WordLevel.elementary,
          phoneticIpa: '/ˈæp.əl/',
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
            WordSense(partOfSpeech: 'verb', koreanMeaning: '예약하다'),
          ],
        ),
        Word(
          id: 'w_0004',
          headword: 'policy',
          level: WordLevel.highSchool,
          senses: <WordSense>[
            WordSense(partOfSpeech: 'noun', koreanMeaning: '정책'),
          ],
        ),
      ],
      sentences: const <GrammarSentence>[],
    );

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(container.dispose);

    // 1. 초등 수준 단어만 사전순(apple, book, zebra)으로 로드
    final initialState = await container.read(
      vocabListViewModelProvider(WordLevel.elementary).future,
    );
    expect(
      initialState.allItems.map((item) => item.word.headword).toList(),
      const <String>['apple', 'book', 'zebra'],
    );
    expect(initialState.allItems.first.masteryStatus, WordMasteryStatus.unstudied);

    final notifier = container.read(
      vocabListViewModelProvider(WordLevel.elementary).notifier,
    );

    // 2. 영단어 및 한국어 뜻 검색 동작 검증
    notifier.setSearchQuery('사과');
    expect(
      container
          .read(vocabListViewModelProvider(WordLevel.elementary))
          .requireValue
          .filteredItems
          .map((item) => item.word.headword)
          .toList(),
      const <String>['apple'],
    );

    notifier.setSearchQuery('bo');
    expect(
      container
          .read(vocabListViewModelProvider(WordLevel.elementary))
          .requireValue
          .filteredItems
          .map((item) => item.word.headword)
          .toList(),
      const <String>['book'],
    );
    notifier.setSearchQuery('');

    // 3. 이해도 변경: 미학습 -> 오답 -> 학습 중 -> 확실함
    final appleItem = initialState.allItems.first;
    final wrongItem = await notifier.updateWordMastery(
      item: appleItem,
      rating: ReviewRating.again,
    );
    expect(wrongItem?.masteryStatus, WordMasteryStatus.wrong);

    final learningItem = await notifier.updateWordMastery(
      item: wrongItem!,
      rating: ReviewRating.good,
    );
    expect(learningItem?.masteryStatus, WordMasteryStatus.learning);

    final masteredItem = await notifier.updateWordMastery(
      item: learningItem!,
      rating: ReviewRating.easy,
    );
    expect(masteredItem?.masteryStatus, WordMasteryStatus.mastered);
    expect(masteredItem?.progress?.isExcluded, isTrue);

    // 4. 이해도 상태 필터링 검증
    notifier.setStatusFilter(WordMasteryStatus.mastered);
    final filtered = container
        .read(vocabListViewModelProvider(WordLevel.elementary))
        .requireValue
        .filteredItems;
    expect(filtered.length, 1);
    expect(filtered.first.word.headword, 'apple');
  });
}
