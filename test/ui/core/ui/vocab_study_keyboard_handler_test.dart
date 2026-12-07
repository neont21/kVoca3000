import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/core/ui/vocab_study_keyboard_handler.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('VocabStudyKeyboardHandler (#1 & #4)', () {
    testWidgets('4지선다에서 1~4로 보기 선택 시 키보드 모드가 활성화되고, 정답 후 Q/W/E·오답 후 Enter가 동작한다', (
      tester,
    ) async {
      final selectedOptions = <int>[];
      final ratedConfidences = <ReviewRating>[];
      var nextAfterWrongCount = 0;

      var hasAnsweredQuiz = false;
      var isSelectedOptionCorrect = false;
      late StateSetter rebuild;

      final container = ProviderContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return VocabStudyKeyboardHandler(
                  enabled: true,
                  studyMode: VocabStudyMode.multipleChoice,
                  isRevealed: false,
                  hasAnsweredQuiz: hasAnsweredQuiz,
                  isSelectedOptionCorrect: isSelectedOptionCorrect,
                  quizOptionCount: 4,
                  onSelectQuizOption: selectedOptions.add,
                  onRateQuizConfidence: ratedConfidences.add,
                  onNextAfterWrongQuiz: () => nextAfterWrongCount += 1,
                  onRevealFlashcard: () {},
                  onRateFlashcard: (_) {},
                  child: const Scaffold(body: SizedBox.shrink()),
                );
              },
            ),
          ),
        ),
      );

      // 초기에는 키보드 모드가 비활성화(힌트 숨김) 상태여야 합니다.
      expect(container.read(keyboardModeProvider), isFalse);

      // 1) 미응답 상태에서 숫자 키 2 입력 → 1번 인덱스 선택 & 키보드 모드 활성화
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit2);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit2);
      expect(selectedOptions, <int>[1]);
      expect(container.read(keyboardModeProvider), isTrue);

      // 넘패드 4 입력 → 3번 인덱스 선택
      await tester.sendKeyDownEvent(LogicalKeyboardKey.numpad4);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.numpad4);
      expect(selectedOptions, <int>[1, 3]);

      // 2) 정답 후 확신도 평가 상태에서 Q / W / E → hard / good / easy
      rebuild(() {
        hasAnsweredQuiz = true;
        isSelectedOptionCorrect = true;
      });
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyQ);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyW);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.keyE);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.keyE);
      expect(ratedConfidences, <ReviewRating>[
        ReviewRating.hard,
        ReviewRating.good,
        ReviewRating.easy,
      ]);

      // 3) 오답 후 상태에서 Enter / Space → 다음 단어 이동
      rebuild(() {
        hasAnsweredQuiz = true;
        isSelectedOptionCorrect = false;
      });
      await tester.pump();

      await tester.sendKeyDownEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      expect(nextAfterWrongCount, 2);

      // 4) 마우스 클릭은 키보드 모드를 유지하고, 손가락 터치는 키보드 모드를 해제한다
      final mouseGesture = await tester.createGesture(
        kind: PointerDeviceKind.mouse,
      );
      await mouseGesture.down(const Offset(50, 50));
      await mouseGesture.up();
      await tester.pump();
      expect(container.read(keyboardModeProvider), isTrue);

      final touchGesture = await tester.createGesture(
        kind: PointerDeviceKind.touch,
      );
      await touchGesture.down(const Offset(50, 50));
      await touchGesture.up();
      await tester.pump();
      expect(container.read(keyboardModeProvider), isFalse);
    });

    testWidgets('플래시카드에서 Space로 답안을 공개하고 Q/W/E/R로 4단계 FSRS 평점을 제출한다', (
      tester,
    ) async {
      var revealCount = 0;
      final rated = <ReviewRating>[];
      var isRevealed = false;
      late StateSetter rebuild;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return VocabStudyKeyboardHandler(
                  enabled: true,
                  studyMode: VocabStudyMode.flashcard,
                  isRevealed: isRevealed,
                  hasAnsweredQuiz: false,
                  isSelectedOptionCorrect: false,
                  quizOptionCount: 0,
                  onSelectQuizOption: (_) {},
                  onRateQuizConfidence: (_) {},
                  onNextAfterWrongQuiz: () {},
                  onRevealFlashcard: () => revealCount += 1,
                  onRateFlashcard: rated.add,
                  child: const Scaffold(body: SizedBox.shrink()),
                );
              },
            ),
          ),
        ),
      );

      await tester.sendKeyDownEvent(LogicalKeyboardKey.space);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.space);
      expect(revealCount, 1);

      rebuild(() => isRevealed = true);
      await tester.pump();

      for (final key in const <LogicalKeyboardKey>[
        LogicalKeyboardKey.keyQ,
        LogicalKeyboardKey.keyW,
        LogicalKeyboardKey.keyE,
        LogicalKeyboardKey.keyR,
      ]) {
        await tester.sendKeyDownEvent(key);
        await tester.sendKeyUpEvent(key);
      }

      expect(rated, <ReviewRating>[
        ReviewRating.again,
        ReviewRating.hard,
        ReviewRating.good,
        ReviewRating.easy,
      ]);
    });

    testWidgets('텍스트 입력 포커스 중이거나 비활성 탭(TickerMode=false) 또는 모달 열림 중에는 단축키를 무시한다', (
      tester,
    ) async {
      final selectedOptions = <int>[];
      final focusNode = FocusNode();
      addTearDown(focusNode.dispose);

      var tickerEnabled = true;
      late StateSetter rebuild;
      late BuildContext scaffoldContext;

      await tester.pumpWidget(
        ProviderScope(
          child: MaterialApp(
            theme: AppTheme.light(),
            home: StatefulBuilder(
              builder: (context, setState) {
                rebuild = setState;
                return TickerMode(
                  enabled: tickerEnabled,
                  child: VocabStudyKeyboardHandler(
                    enabled: true,
                    studyMode: VocabStudyMode.multipleChoice,
                    isRevealed: false,
                    hasAnsweredQuiz: false,
                    isSelectedOptionCorrect: false,
                    quizOptionCount: 4,
                    onSelectQuizOption: selectedOptions.add,
                    onRateQuizConfidence: (_) {},
                    onNextAfterWrongQuiz: () {},
                    onRevealFlashcard: () {},
                    onRateFlashcard: (_) {},
                    child: Scaffold(
                      body: Builder(
                        builder: (innerContext) {
                          scaffoldContext = innerContext;
                          return TextField(focusNode: focusNode);
                        },
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
      );

      // 1) TextField 포커스 중 → 무시
      focusNode.requestFocus();
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
      expect(selectedOptions, isEmpty);

      // 2) 포커스 해제 후 비활성 탭(TickerMode=false) → 무시
      focusNode.unfocus();
      rebuild(() => tickerEnabled = false);
      await tester.pump();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
      expect(selectedOptions, isEmpty);

      // 3) 활성 탭이지만 모달 다이얼로그가 최상단에 열려 있음 → 무시
      rebuild(() => tickerEnabled = true);
      await tester.pump();
      showDialog<void>(
        context: scaffoldContext,
        builder: (dialogContext) => const AlertDialog(title: Text('필터')),
      );
      await tester.pumpAndSettle();
      await tester.sendKeyDownEvent(LogicalKeyboardKey.digit1);
      await tester.sendKeyUpEvent(LogicalKeyboardKey.digit1);
      expect(selectedOptions, isEmpty);
    });
  });
}
