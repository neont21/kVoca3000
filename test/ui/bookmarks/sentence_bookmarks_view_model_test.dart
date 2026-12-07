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
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmark_study_view_model.dart';
import 'package:k_voca_3000/ui/bookmarks/view_models/sentence_bookmarks_view_model.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/sentence_bookmark_study_screen.dart';
import 'package:k_voca_3000/ui/bookmarks/widgets/sentence_bookmarks_screen.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunk_highlight_quiz_card.dart';
import 'package:k_voca_3000/utils/result.dart';
import 'package:material_ui/material_ui.dart';

const List<GrammarSentence> _sampleSentences = <GrammarSentence>[
  GrammarSentence(
    id: 's_0001',
    englishText: 'She runs fast.',
    koreanTranslation: '그녀는 빠르게 달린다.',
    grammarCategory: GrammarCategory.tensesAndModals,
    curriculumFormId: 1,
    curriculumFormName: '현재시제',
    recommendedSchoolLevel: SchoolLevel.middle,
    linkedWordIds: <String>[],
    chunks: <ChunkToken>[
      ChunkToken(startIndex: 0, endIndex: 3, role: ChunkRole.subject, label: 'S'),
      ChunkToken(startIndex: 4, endIndex: 8, role: ChunkRole.verb, label: 'V'),
      ChunkToken(
        startIndex: 9,
        endIndex: 13,
        role: ChunkRole.modifier,
        label: 'M',
      ),
    ],
    scrambleTokens: <String>[],
  ),
  GrammarSentence(
    id: 's_0002',
    englishText: 'Tom reads books.',
    koreanTranslation: '톰은 책을 읽는다.',
    grammarCategory: GrammarCategory.sentencePatternsAndVoice,
    curriculumFormId: 2,
    curriculumFormName: '3형식',
    recommendedSchoolLevel: SchoolLevel.middle,
    linkedWordIds: <String>[],
    chunks: <ChunkToken>[
      ChunkToken(startIndex: 0, endIndex: 3, role: ChunkRole.subject, label: 'S'),
      ChunkToken(startIndex: 4, endIndex: 9, role: ChunkRole.verb, label: 'V'),
      ChunkToken(
        startIndex: 10,
        endIndex: 15,
        role: ChunkRole.object,
        label: 'O',
      ),
    ],
    scrambleTokens: <String>[],
  ),
];

Future<db.AppDatabase> _createSeededDatabase() async {
  final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());

  await ContentSyncLocalService(
    contentSyncDao: testDatabase.contentSyncDao,
  ).applyBundle(
    manifest: BundleManifest(
      bundleId: 'test',
      bundleVersion: 1,
      publishedAt: DateTime.utc(2026, 12, 6),
      wordCount: 0,
      sentenceCount: _sampleSentences.length,
      sha256: 'sha',
    ),
    words: const <Word>[],
    sentences: _sampleSentences,
  );
  return testDatabase;
}

void main() {
  group('SentenceBookmarksViewModel & SentenceBookmarkStudyViewModel', () {
    test('SentenceBookmarksViewModel이 북마크 구문을 조회·검색·카테고리 필터링 및 해제한다', () async {
      final testDatabase = await _createSeededDatabase();
      addTearDown(testDatabase.close);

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
      notifier.setSearchQuery('3형식');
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
    });

    test(
      'SentenceBookmarkStudyViewModel이 선택한 문장부터 끊어 읽기 채점·기록 저장 및 복습 중 북마크 해제를 수행한다',
      () async {
        final testDatabase = await _createSeededDatabase();
        addTearDown(testDatabase.close);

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

        final studyNotifier = container.read(
          sentenceBookmarkStudyViewModelProvider.notifier,
        );
        studyNotifier.startSession(sentences: _sampleSentences, initialIndex: 0);

        // 1) 오답 제출 시 오답 해설 생성
        studyNotifier.selectBrush(ChunkHighlightBucket.subject);
        studyNotifier.toggleWordAssignment(0);
        await studyNotifier.submitChunkingQuiz();

        expect(
          container.read(sentenceBookmarkStudyViewModelProvider).quizFeedback,
          QuizFeedback.incorrect,
        );
        expect(
          container
              .read(sentenceBookmarkStudyViewModelProvider)
              .mistakeExplanations,
          isNotEmpty,
        );

        // 2) 정답 제출 시 정답 판정 및 GrammarAttempt 저장
        studyNotifier.selectBrush(ChunkHighlightBucket.verb);
        studyNotifier.toggleWordAssignment(1);
        studyNotifier.selectBrush(ChunkHighlightBucket.modifier);
        studyNotifier.toggleWordAssignment(2);
        await studyNotifier.submitChunkingQuiz();

        expect(
          container.read(sentenceBookmarkStudyViewModelProvider).quizFeedback,
          QuizFeedback.correct,
        );

        final attemptsResult = await container
            .read(grammarRepositoryProvider)
            .getAllAttemptsBySentenceId();
        final attempt = switch (attemptsResult) {
          Ok(:final value) => value['s_0001'],
          Error() => null,
        };
        expect(attempt?.isCorrect, isTrue);

        // 3) 복습 중 현재 문장 북마크 해제 → 두 번째 문장으로 인덱스 꼬임 없이 전환
        await studyNotifier.removeCurrentBookmark();
        final afterRemove = container.read(
          sentenceBookmarkStudyViewModelProvider,
        );
        expect(afterRemove.queue.map((sentence) => sentence.id), <String>[
          's_0002',
        ]);
        expect(afterRemove.currentIndex, 0);
        expect(afterRemove.currentSentence?.id, 's_0002');

        // 4) 마지막 문장 다음 이동 시 세션 완료
        studyNotifier.moveToNextSentence();
        expect(
          container
              .read(sentenceBookmarkStudyViewModelProvider)
              .isSessionComplete,
          isTrue,
        );
      },
    );

    testWidgets('북마크 구문 목록에서 특정 문장 카드를 탭하면 해당 문장의 끊어 읽기 복습 화면으로 진입한다', (
      tester,
    ) async {
      final testDatabase = await _createSeededDatabase();
      addTearDown(testDatabase.close);

      final container = ProviderContainer(
        overrides: [
          appDatabaseProvider.overrideWithValue(testDatabase),
          ttsAvailabilityProvider.overrideWith((ref) async => false),
        ],
      );
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: const SentenceBookmarksScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('저장된 구문이 없습니다'), findsOneWidget);

      await container
          .read(bookmarkRepositoryProvider)
          .setBookmarked(
            itemType: BookmarkItemType.sentence,
            itemId: 's_0001',
            isBookmarked: true,
          );
      await container
          .read(bookmarkRepositoryProvider)
          .setBookmarked(
            itemType: BookmarkItemType.sentence,
            itemId: 's_0002',
            isBookmarked: true,
          );
      // bookmarkedSentenceIdsStreamProvider 구독을 통해 수동 invalidate 없이 자동 갱신되어야 합니다.
      await tester.pumpAndSettle();

      expect(find.text('북마크 구문장 (2)'), findsOneWidget);
      expect(find.text('Tom reads books.'), findsOneWidget);

      // 두 번째 문장 카드를 직접 골라 탭하면 해당 문장의 단일 끊어 읽기 화면으로 진입 (하단 복습 마치기 버튼 없음)
      await tester.tap(find.text('Tom reads books.'));
      await tester.pumpAndSettle();

      expect(find.byType(SentenceBookmarkStudyScreen), findsOneWidget);
      expect(find.byType(ChunkHighlightQuizCard), findsOneWidget);
      expect(find.text('구문 끊어 읽기'), findsOneWidget);
      expect(find.text('Tom'), findsOneWidget);
      expect(find.text('reads'), findsOneWidget);
      expect(find.text('books.'), findsOneWidget);
      expect(find.textContaining('복습 마치기'), findsNothing);
      expect(find.textContaining('다음 구문'), findsNothing);
    });
  });
}
