import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/dependencies.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart'
    show AppDatabase;
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/main.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/core/ui/bookmark_toggle_button.dart';
import 'package:k_voca_3000/ui/grammar_track/view_models/grammar_track_ui_state.dart';
import 'package:k_voca_3000/ui/grammar_track/widgets/chunk_highlight_quiz_card.dart';
import 'package:k_voca_3000/ui/home/view_models/content_update_notice_provider.dart';
import 'package:k_voca_3000/ui/home/widgets/content_update_notice_banner.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:k_voca_3000/ui/vocab_track/widgets/vocab_quiz_card.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/fakes/fake_asset_bundle.dart';

ProviderContainer _createTestContainer() {
  final testDatabase = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(testDatabase.close);

  final container = ProviderContainer(
    overrides: [
      appDatabaseProvider.overrideWithValue(testDatabase),
      assetBundleLoaderServiceProvider.overrideWithValue(
        AssetBundleLoaderService(
          assetBundle: FakeAssetBundle(const <String, String>{}),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container;
}

void main() {
  testWidgets(
    '홈 화면은 Android·iOS 터치 타깃 및 라벨 접근성 가이드라인을 통과하고 히트맵을 단일 요약으로 제공한다',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final semanticsHandle = tester.ensureSemantics();
      try {
        final container = _createTestContainer();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KVocaApp(),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        expect(
          find.bySemanticsLabel(RegExp(r'최근 16주 학습 잔디, 총 \d+일 학습 기록')),
          findsOneWidget,
        );

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'VocabQuizCard와 BookmarkToggleButton은 컴팩트 높이에서도 48dp 터치 타깃과 접근성 가이드라인을 충족한다',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(375, 660);
      addTearDown(tester.view.reset);

      final semanticsHandle = tester.ensureSemantics();
      try {
        final sampleWord = Word(
          id: 'word_policy',
          headword: 'policy',
          phoneticIpa: '/ˈpɑːləsi/',
          level: WordLevel.common,
          senses: const <WordSense>[
            WordSense(partOfSpeech: 'n.', koreanMeaning: '정책, 방침'),
          ],
        );
        final sampleCard = VocabStudyCard(
          word: sampleWord,
          progress: StudyProgress.initial(
            wordId: sampleWord.id,
            now: DateTime.utc(2026, 12, 3),
          ),
        );
        const sampleOptions = <VocabQuizOption>[
          VocabQuizOption(wordId: 'word_policy', label: '정책, 방침', isCorrect: true),
          VocabQuizOption(wordId: 'word_mode', label: '방식, 형태', isCorrect: false),
          VocabQuizOption(wordId: 'word_doubt', label: '의심, 의문', isCorrect: false),
          VocabQuizOption(wordId: 'word_leather', label: '가죽', isCorrect: false),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: VocabQuizCard(
                  card: sampleCard,
                  options: sampleOptions,
                  selectedOptionIndex: 0,
                  onSelectOption: (_) {},
                  isBookmarked: true,
                  onToggleBookmark: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final bookmarkSize = tester.getSize(find.byType(BookmarkToggleButton));
        expect(
          bookmarkSize.width,
          greaterThanOrEqualTo(AppDimensions.minTouchTargetSize),
        );
        expect(
          bookmarkSize.height,
          greaterThanOrEqualTo(AppDimensions.minTouchTargetSize),
        );

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    'ChunkHighlightQuizCard의 브러시 칩과 단어 칩은 48dp 터치 타깃과 접근성 가이드라인을 충족한다',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final semanticsHandle = tester.ensureSemantics();
      try {
        const sampleSentence = GrammarSentence(
          id: 'sent_a11y_01',
          englishText: 'She studies English daily.',
          koreanTranslation: '그녀는 매일 영어를 공부한다.',
          grammarCategory: GrammarCategory.sentencePatternsAndVoice,
          curriculumFormId: 1,
          curriculumFormName: '3형식',
          recommendedSchoolLevel: SchoolLevel.high,
          linkedWordIds: <String>['word_study'],
          chunks: <ChunkToken>[
            ChunkToken(
              startIndex: 0,
              endIndex: 3,
              role: ChunkRole.subject,
              label: 'S',
            ),
            ChunkToken(
              startIndex: 4,
              endIndex: 11,
              role: ChunkRole.verb,
              label: 'V',
            ),
            ChunkToken(
              startIndex: 12,
              endIndex: 19,
              role: ChunkRole.object,
              label: 'O',
            ),
            ChunkToken(
              startIndex: 20,
              endIndex: 25,
              role: ChunkRole.modifier,
              label: 'M',
              parenthesized: true,
            ),
          ],
        );
        const wordTokens = <QuizWordToken>[
          QuizWordToken(
            index: 0,
            text: 'She',
            chunkIndex: 0,
            expectedBucket: ChunkHighlightBucket.subject,
          ),
          QuizWordToken(
            index: 1,
            text: 'studies',
            chunkIndex: 1,
            expectedBucket: ChunkHighlightBucket.verb,
          ),
          QuizWordToken(
            index: 2,
            text: 'English',
            chunkIndex: 2,
            expectedBucket: ChunkHighlightBucket.objectComplement,
          ),
          QuizWordToken(
            index: 3,
            text: 'daily.',
            chunkIndex: 3,
            expectedBucket: ChunkHighlightBucket.modifier,
          ),
        ];

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: ChunkHighlightQuizCard(
                  sentence: sampleSentence,
                  wordTokens: wordTokens,
                  activeBrush: ChunkHighlightBucket.subject,
                  assignedBuckets: const <int, ChunkHighlightBucket>{
                    0: ChunkHighlightBucket.subject,
                  },
                  feedback: QuizFeedback.pending,
                  mistakeExplanations: const [],
                  canSubmit: true,
                  onSelectBrush: (_) {},
                  onToggleWord: (_) {},
                  onReset: () {},
                  onSubmit: () {},
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      } finally {
        semanticsHandle.dispose();
      }
    },
  );

  testWidgets(
    '콘텐츠 업데이트 안내 배너는 홈 상단에 표시되고 닫기 버튼 탭 시 숨겨지며 접근성 가이드라인을 충족한다',
    (WidgetTester tester) async {
      tester.view.devicePixelRatio = 1.0;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);

      final semanticsHandle = tester.ensureSemantics();
      try {
        final container = _createTestContainer();
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KVocaApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(ContentUpdateNoticeBanner), findsNothing);

        container
            .read(contentUpdateNoticeProvider.notifier)
            .showNotice('구문·문법 학습 예문이 20개 추가되었습니다.');
        await tester.pumpAndSettle();

        expect(find.byType(ContentUpdateNoticeBanner), findsOneWidget);
        expect(find.text('구문·문법 학습 예문이 20개 추가되었습니다.'), findsOneWidget);

        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));

        await tester.tap(find.byTooltip('업데이트 안내 닫기'));
        await tester.pumpAndSettle();

        expect(find.byType(ContentUpdateNoticeBanner), findsNothing);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump();
      } finally {
        semanticsHandle.dispose();
      }
    },
  );
}
