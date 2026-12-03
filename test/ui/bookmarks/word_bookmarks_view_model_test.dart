import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/user_bookmark.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/bookmark_study_view_model.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/word_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/utils/result.dart';

Future<ProviderContainer> _createSeededContainer() async {
  final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(testDatabase.close);

  await ContentSyncLocalService(
    contentSyncDao: testDatabase.contentSyncDao,
  ).applyBundle(
    manifest: BundleManifest(
      bundleId: 'test',
      bundleVersion: 1,
      publishedAt: DateTime.utc(2026, 12, 2),
      wordCount: 4,
      sentenceCount: 0,
      sha256: 'sha',
    ),
    words: const <Word>[
      Word(
        id: 'w_0001',
        headword: 'zebra',
        level: WordLevel.elementary,
        senses: <WordSense>[
          WordSense(partOfSpeech: '명사', koreanMeaning: '얼룩말'),
        ],
      ),
      Word(
        id: 'w_0002',
        headword: 'apple',
        level: WordLevel.elementary,
        senses: <WordSense>[
          WordSense(partOfSpeech: '명사', koreanMeaning: '사과'),
        ],
      ),
      Word(
        id: 'w_0003',
        headword: 'book',
        level: WordLevel.common,
        senses: <WordSense>[
          WordSense(partOfSpeech: '명사', koreanMeaning: '책'),
        ],
      ),
      Word(
        id: 'w_0004',
        headword: 'cloud',
        level: WordLevel.highSchool,
        senses: <WordSense>[
          WordSense(partOfSpeech: '명사', koreanMeaning: '구름'),
        ],
      ),
    ],
    sentences: const <GrammarSentence>[],
  );

  final container = ProviderContainer(
    overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  test('WordBookmarksViewModel이 북마크된 단어만 사전순 조회·검색하고 해제 시 반영한다', () async {
    final container = await _createSeededContainer();
    final bookmarkRepo = container.read(bookmarkRepositoryProvider);

    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0001',
      isBookmarked: true,
    );
    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0002',
      isBookmarked: true,
    );

    final initial = await container.read(wordBookmarksViewModelProvider.future);
    expect(
      initial.allItems.map((item) => item.word.headword).toList(),
      const <String>['apple', 'zebra'],
    );

    container
        .read(wordBookmarksViewModelProvider.notifier)
        .setSearchQuery('얼룩');
    final searched = container.read(wordBookmarksViewModelProvider).value!;
    expect(searched.filteredItems.single.word.headword, 'zebra');

    await container
        .read(wordBookmarksViewModelProvider.notifier)
        .setWordBookmarked(wordId: 'w_0001', isBookmarked: false);
    final activeIds = await bookmarkRepo.getActiveIdsByType(
      BookmarkItemType.word,
    );
    switch (activeIds) {
      case Ok(:final value):
        expect(value, const <String>{'w_0002'});
      case Error(:final error):
        fail('북마크 조회 실패: $error');
    }
  });

  test('BookmarkStudyViewModel이 북마크 단어만으로 집중 복습 세션을 진행하고 FSRS 진도를 저장한다', () async {
    final container = await _createSeededContainer();
    final bookmarkRepo = container.read(bookmarkRepositoryProvider);

    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.word,
      itemId: 'w_0002',
      isBookmarked: true,
    );

    final studyProvider = bookmarkStudyViewModelProvider(
      VocabStudyMode.flashcard,
    );
    final initial = await container.read(studyProvider.future);
    expect(initial.queue, hasLength(1));
    expect(initial.currentCard?.word.headword, 'apple');

    final notifier = container.read(studyProvider.notifier);
    notifier.revealAnswer();
    expect(container.read(studyProvider).value?.isRevealed, isTrue);

    await notifier.submitRating(ReviewRating.good);
    final finished = container.read(studyProvider).value!;
    expect(finished.currentCard, isNull);
    expect(finished.completedCount, 1);

    final savedProgress = await container
        .read(studyProgressRepositoryProvider)
        .getProgressByWordId('w_0002');
    switch (savedProgress) {
      case Ok(:final value):
        expect(value?.repetitions, 1);
      case Error(:final error):
        fail('진도 조회 실패: $error');
    }
  });
}
