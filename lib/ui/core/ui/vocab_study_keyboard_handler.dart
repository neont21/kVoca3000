import 'package:flutter/gestures.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/vocab_track/view_models/vocab_track_ui_state.dart';
import 'package:material_ui/material_ui.dart';

/// 현재 세션에서 하드웨어 키보드 학습 단축키가 1회 이상 사용되었는지 관리하는 Notifier입니다.
///
/// 초기값은 `false`로, 터치 전용 모바일·모바일 웹 화면에는 키캡 힌트를 노출하지 않고
/// 사용자가 `1~4` 등 단축키를 처음 누른 순간부터 키 힌트를 자동으로 표시합니다.
final class KeyboardModeNotifier extends Notifier<bool> {
  @override
  bool build() => false;

  /// 하드웨어 키보드 단축키 입력이 감지되었을 때 키보드 모드를 활성화합니다.
  void activate() {
    if (!state) {
      state = true;
    }
  }

  /// 손가락 터치 입력이 감지되었을 때 키보드 모드 힌트를 다시 숨깁니다.
  void deactivate() {
    if (state) {
      state = false;
    }
  }
}

/// 키보드 모드 활성화 여부(키캡 힌트 노출 여부) Provider.
final NotifierProvider<KeyboardModeNotifier, bool> keyboardModeProvider =
    NotifierProvider<KeyboardModeNotifier, bool>(KeyboardModeNotifier.new);

/// 버튼 내부에 표시하는 소형 키캡 단축키 힌트 배지입니다.
final class KeycapHintBadge extends StatelessWidget {
  /// [KeycapHintBadge] 인스턴스를 생성합니다.
  const KeycapHintBadge({
    super.key,
    required this.label,
    required this.foregroundColor,
  });

  /// 표시할 키 이름 (예: `Q`, `W`, `E`, `R`, `Enter`, `Space`).
  final String label;

  /// 버튼 전경색과 조화를 이루는 텍스트·테두리 기준 색상.
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return ExcludeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
        decoration: BoxDecoration(
          color: foregroundColor.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(AppDimensions.radiusExtraSmall),
          border: Border.all(
            color: foregroundColor.withValues(alpha: 0.32),
            width: AppDimensions.borderWidthThin,
          ),
        ),
        child: Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: foregroundColor,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

/// `[단어 학습]` 및 `북마크 집중 복습`의 4지선다·플래시카드 키보드 단축키를 처리하는 위젯입니다.
///
/// - **4지선다 미응답**: `1`~`4` (상단 숫자 키 · 넘패드) → 보기 선택
/// - **4지선다 정답 후 확신도**: `Q` / `W` / `E` (`PhysicalKeyboardKey`, 한글 IME 호환) → 긴가민가 / 보통 / 확실함
/// - **4지선다 오답 후 이동**: `Enter` / `Space` → 다음 단어
/// - **플래시카드 앞면**: `Space` / `Enter` → 뜻과 예문 보기
/// - **플래시카드 뒷면**: `Q` / `W` / `E` / `R` (`PhysicalKeyboardKey`) → 다시 / 어려움 / 보통 / 쉬움
final class VocabStudyKeyboardHandler extends ConsumerStatefulWidget {
  /// [VocabStudyKeyboardHandler] 인스턴스를 생성합니다.
  const VocabStudyKeyboardHandler({
    super.key,
    required this.enabled,
    required this.studyMode,
    required this.isRevealed,
    required this.hasAnsweredQuiz,
    required this.isSelectedOptionCorrect,
    required this.quizOptionCount,
    required this.onSelectQuizOption,
    required this.onRateQuizConfidence,
    required this.onNextAfterWrongQuiz,
    required this.onRevealFlashcard,
    required this.onRateFlashcard,
    required this.child,
  });

  /// 현재 활성 카드가 존재해 단축키 입력을 받을 수 있는지 여부.
  final bool enabled;

  /// 현재 학습 모드 (플래시카드 또는 4지선다).
  final VocabStudyMode studyMode;

  /// 플래시카드 뒷면 공개 여부.
  final bool isRevealed;

  /// 4지선다 보기 선택 완료 여부.
  final bool hasAnsweredQuiz;

  /// 4지선다 선택한 보기의 정답 여부.
  final bool isSelectedOptionCorrect;

  /// 현재 4지선다 보기 개수.
  final int quizOptionCount;

  /// 4지선다 보기 선택 콜백.
  final ValueChanged<int> onSelectQuizOption;

  /// 4지선다 정답 후 확신도 평가 콜백.
  final ValueChanged<ReviewRating> onRateQuizConfidence;

  /// 4지선다 오답 후 다음 단어 이동 콜백.
  final VoidCallback onNextAfterWrongQuiz;

  /// 플래시카드 답안 공개 콜백.
  final VoidCallback onRevealFlashcard;

  /// 플래시카드 4단계 FSRS 평점 제출 콜백.
  final ValueChanged<ReviewRating> onRateFlashcard;

  /// 하위 위젯 트리.
  final Widget child;

  @override
  ConsumerState<VocabStudyKeyboardHandler> createState() =>
      _VocabStudyKeyboardHandlerState();
}

final class _VocabStudyKeyboardHandlerState
    extends ConsumerState<VocabStudyKeyboardHandler> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_handleKeyEvent);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_handleKeyEvent);
    super.dispose();
  }

  bool _handleKeyEvent(KeyEvent event) {
    // 키 반복(KeyRepeatEvent) 및 KeyUpEvent를 차단해 실수 연타를 방지합니다.
    if (event is! KeyDownEvent) {
      return false;
    }
    if (!mounted || !widget.enabled) {
      return false;
    }

    // OS/브라우저 수정자 조합(Cmd/Ctrl/Alt)은 절대 가로채지 않습니다.
    final keyboard = HardwareKeyboard.instance;
    if (keyboard.isControlPressed ||
        keyboard.isMetaPressed ||
        keyboard.isAltPressed) {
      return false;
    }

    // 비활성 탭(IndexedStack), 모달 시트·다이얼로그 최상단, 텍스트 입력 포커스 중에는 무시합니다.
    if (!TickerMode.valuesOf(context).enabled) {
      return false;
    }
    if (ModalRoute.of(context)?.isCurrent != true) {
      return false;
    }
    if (_isEditableTextFocused()) {
      return false;
    }

    final handled = switch (widget.studyMode) {
      VocabStudyMode.multipleChoice => _handleMultipleChoiceKey(event),
      VocabStudyMode.flashcard => _handleFlashcardKey(event),
    };

    if (handled) {
      ref.read(keyboardModeProvider.notifier).activate();
    }
    return handled;
  }

  bool _handleMultipleChoiceKey(KeyDownEvent event) {
    if (!widget.hasAnsweredQuiz) {
      final optionIndex = _quizOptionIndexForEvent(event);
      if (optionIndex != null && optionIndex < widget.quizOptionCount) {
        widget.onSelectQuizOption(optionIndex);
        return true;
      }
      return false;
    }

    if (widget.isSelectedOptionCorrect) {
      final rating = _quizConfidenceRatingForEvent(event);
      if (rating != null) {
        widget.onRateQuizConfidence(rating);
        return true;
      }
      return false;
    }

    if (_isConfirmKey(event)) {
      widget.onNextAfterWrongQuiz();
      return true;
    }
    return false;
  }

  bool _handleFlashcardKey(KeyDownEvent event) {
    if (!widget.isRevealed) {
      if (_isConfirmKey(event)) {
        widget.onRevealFlashcard();
        return true;
      }
      return false;
    }

    final rating = _flashcardRatingForEvent(event);
    if (rating != null) {
      widget.onRateFlashcard(rating);
      return true;
    }
    return false;
  }

  bool _isConfirmKey(KeyDownEvent event) {
    final physical = event.physicalKey;
    final logical = event.logicalKey;
    return physical == PhysicalKeyboardKey.space ||
        physical == PhysicalKeyboardKey.enter ||
        physical == PhysicalKeyboardKey.numpadEnter ||
        logical == LogicalKeyboardKey.space ||
        logical == LogicalKeyboardKey.enter ||
        logical == LogicalKeyboardKey.numpadEnter;
  }

  int? _quizOptionIndexForEvent(KeyDownEvent event) {
    return switch (event.physicalKey) {
      PhysicalKeyboardKey.digit1 || PhysicalKeyboardKey.numpad1 => 0,
      PhysicalKeyboardKey.digit2 || PhysicalKeyboardKey.numpad2 => 1,
      PhysicalKeyboardKey.digit3 || PhysicalKeyboardKey.numpad3 => 2,
      PhysicalKeyboardKey.digit4 || PhysicalKeyboardKey.numpad4 => 3,
      _ => switch (event.logicalKey) {
        LogicalKeyboardKey.digit1 || LogicalKeyboardKey.numpad1 => 0,
        LogicalKeyboardKey.digit2 || LogicalKeyboardKey.numpad2 => 1,
        LogicalKeyboardKey.digit3 || LogicalKeyboardKey.numpad3 => 2,
        LogicalKeyboardKey.digit4 || LogicalKeyboardKey.numpad4 => 3,
        _ => null,
      },
    };
  }

  ReviewRating? _quizConfidenceRatingForEvent(KeyDownEvent event) {
    return switch (event.physicalKey) {
      PhysicalKeyboardKey.keyQ => ReviewRating.hard,
      PhysicalKeyboardKey.keyW => ReviewRating.good,
      PhysicalKeyboardKey.keyE => ReviewRating.easy,
      _ => switch (event.logicalKey) {
        LogicalKeyboardKey.keyQ => ReviewRating.hard,
        LogicalKeyboardKey.keyW => ReviewRating.good,
        LogicalKeyboardKey.keyE => ReviewRating.easy,
        _ => null,
      },
    };
  }

  ReviewRating? _flashcardRatingForEvent(KeyDownEvent event) {
    return switch (event.physicalKey) {
      PhysicalKeyboardKey.keyQ => ReviewRating.again,
      PhysicalKeyboardKey.keyW => ReviewRating.hard,
      PhysicalKeyboardKey.keyE => ReviewRating.good,
      PhysicalKeyboardKey.keyR => ReviewRating.easy,
      _ => switch (event.logicalKey) {
        LogicalKeyboardKey.keyQ => ReviewRating.again,
        LogicalKeyboardKey.keyW => ReviewRating.hard,
        LogicalKeyboardKey.keyE => ReviewRating.good,
        LogicalKeyboardKey.keyR => ReviewRating.easy,
        _ => null,
      },
    };
  }

  bool _isEditableTextFocused() {
    final focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) {
      return false;
    }
    if (focusContext.widget is EditableText) {
      return true;
    }
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      behavior: HitTestBehavior.translucent,
      onPointerDown: (pointerEvent) {
        if (pointerEvent.kind == PointerDeviceKind.touch) {
          ref.read(keyboardModeProvider.notifier).deactivate();
        }
      },
      child: widget.child,
    );
  }
}
