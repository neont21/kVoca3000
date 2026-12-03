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
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmarks_view_model.dart';
import 'package:k_voca_3000/utils/result.dart';

void main() {
  test('SentenceBookmarksViewModel이 북마크된 구문만 조회·검색·카테고리 필터링 및 해제한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    await ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    ).applyBundle(
      manifest: BundleManifest(
        bundleId: 'test',
        bundleVersion: 1,
        publishedAt: DateTime.utc(2026, 12, 2),
        wordCount: 0,
        sentenceCount: 2,
        sha256: 'sha',
      ),
      words: const <Word>[],
      sentences: const <GrammarSentence>[
        GrammarSentence(
          id: 's_0001',
          englishText: 'She reads a book every morning.',
          koreanTranslation: '그녀는 매일 아침 책을 읽는다.',
          grammarCategory: GrammarCategory.tensesAndModals,
          curriculumFormId: 1,
          curriculumFormName: '현재시제',
          recommendedSchoolLevel: SchoolLevel.middle,
          linkedWordIds: <String>[],
          chunks: <ChunkToken>[],
          scrambleTokens: <String>[],
        ),
        GrammarSentence(
          id: 's_0002',
          englishText: 'The house that Jack built is old.',
          koreanTranslation: '잭이 지은 그 집은 오래되었다.',
          grammarCategory: GrammarCategory.relativesAndConjunctions,
          curriculumFormId: 2,
          curriculumFormName: '목적격 관계대명사',
          recommendedSchoolLevel: SchoolLevel.high,
          linkedWordIds: <String>[],
          chunks: <ChunkToken>[],
          scrambleTokens: <String>[],
        ),
      ],
    );

    final container = ProviderContainer(
      overrides: [appDatabaseProvider.overrideWithValue(testDatabase)],
    );
    addTearDown(container.dispose);

    final bookmarkRepo = container.read(bookmarkRepositoryProvider);
    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.sentence,
      itemId: 's_0001',
      isBookmarked: true,
    );
    await bookmarkRepo.setBookmarked(
      itemType: BookmarkItemType.sentence,
      itemId: 's_0002',
      isBookmarked: true,
    );

    final initial = await container.read(
      sentenceBookmarksViewModelProvider.future,
    );
    expect(initial.allSentences, hasLength(2));

    final notifier = container.read(
      sentenceBookmarksViewModelProvider.notifier,
    );
    notifier.setSearchQuery('관계대명사');
    expect(
      container
          .read(sentenceBookmarksViewModelProvider)
          .value!
          .filteredSentences
          .single
          .id,
      's_0002',
    );

    notifier.setSearchQuery('');
    notifier.setCategoryFilter(GrammarCategory.tensesAndModals);
    expect(
      container
          .read(sentenceBookmarksViewModelProvider)
          .value!
          .filteredSentences
          .single
          .id,
      's_0001',
    );

    await notifier.setSentenceBookmarked(
      sentenceId: 's_0001',
      isBookmarked: false,
    );
    final activeIds = await bookmarkRepo.getActiveIdsByType(
      BookmarkItemType.sentence,
    );
    switch (activeIds) {
      case Ok(:final value):
        expect(value, const <String>{'s_0002'});
      case Error(:final error):
        fail('구문 북마크 조회 실패: $error');
    }
  });
}
