import 'package:material_ui/material_ui.dart';

/// Track 2 구문·문법 학습의 끊어 읽기(Chunking) 시각화를 위한 [ThemeExtension]입니다.
///
/// 색상을 위젯에 하드코딩하지 않고 현재 [ColorScheme]으로부터 파생된
/// 전경색(텍스트·배지)과 컨테이너 배경색을 제공하여 라이트/다크 모드 일관성을 유지합니다.
@immutable
final class SyntaxHighlightTheme extends ThemeExtension<SyntaxHighlightTheme> {
  /// 모든 구문 성분 하이라이트 색상 토큰을 명시적으로 주입받는 생성자.
  const SyntaxHighlightTheme({
    required this.subjectForeground,
    required this.subjectContainer,
    required this.verbForeground,
    required this.verbContainer,
    required this.objectComplementForeground,
    required this.objectComplementContainer,
    required this.modifierForeground,
    required this.modifierContainer,
  });

  /// 주어진 Material 3 [colorScheme]으로부터 조화롭고 뚜렷하게 구분되는
  /// 4개 색상 계열의 끊어 읽기 토큰을 파생합니다.
  ///
  /// - 주어(Subject): 파랑/인디고 계열 (`primary`)
  /// - 동사(Verb): 빨강/코랄 계열 (`error`)
  /// - 목적어·보어(Object/Complement): 초록/에메랄드 계열
  /// - 수식어구 괄호(Modifier): 앰버/노랑 계열 (주어와 명확히 구분)
  factory SyntaxHighlightTheme.fromColorScheme(ColorScheme colorScheme) {
    final objectComplementScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF15803D),
      brightness: colorScheme.brightness,
    );
    final modifierScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB45309),
      brightness: colorScheme.brightness,
    );

    return SyntaxHighlightTheme(
      subjectForeground: colorScheme.onPrimaryContainer,
      subjectContainer: colorScheme.primaryContainer,
      verbForeground: colorScheme.onErrorContainer,
      verbContainer: colorScheme.errorContainer,
      objectComplementForeground: objectComplementScheme.onPrimaryContainer,
      objectComplementContainer: objectComplementScheme.primaryContainer,
      modifierForeground: modifierScheme.onPrimaryContainer,
      modifierContainer: modifierScheme.primaryContainer,
    );
  }

  /// 주어(S) 텍스트 및 배지 전경색.
  final Color subjectForeground;

  /// 주어(S) 하이라이트 컨테이너 배경색.
  final Color subjectContainer;

  /// 동사(V) 텍스트 및 배지 전경색.
  final Color verbForeground;

  /// 동사(V) 하이라이트 컨테이너 배경색.
  final Color verbContainer;

  /// 목적어·보어(O/C) 텍스트 및 배지 전경색.
  final Color objectComplementForeground;

  /// 목적어·보어(O/C) 하이라이트 컨테이너 배경색.
  final Color objectComplementContainer;

  /// 수식어구(Modifier) 괄호 및 텍스트 전경색.
  final Color modifierForeground;

  /// 수식어구(Modifier) 하이라이트 컨테이너 배경색.
  final Color modifierContainer;

  @override
  SyntaxHighlightTheme copyWith({
    Color? subjectForeground,
    Color? subjectContainer,
    Color? verbForeground,
    Color? verbContainer,
    Color? objectComplementForeground,
    Color? objectComplementContainer,
    Color? modifierForeground,
    Color? modifierContainer,
  }) {
    return SyntaxHighlightTheme(
      subjectForeground: subjectForeground ?? this.subjectForeground,
      subjectContainer: subjectContainer ?? this.subjectContainer,
      verbForeground: verbForeground ?? this.verbForeground,
      verbContainer: verbContainer ?? this.verbContainer,
      objectComplementForeground:
          objectComplementForeground ?? this.objectComplementForeground,
      objectComplementContainer:
          objectComplementContainer ?? this.objectComplementContainer,
      modifierForeground: modifierForeground ?? this.modifierForeground,
      modifierContainer: modifierContainer ?? this.modifierContainer,
    );
  }

  @override
  SyntaxHighlightTheme lerp(
    covariant ThemeExtension<SyntaxHighlightTheme>? other,
    double interpolationFactor,
  ) {
    if (other is! SyntaxHighlightTheme) {
      return this;
    }
    return SyntaxHighlightTheme(
      subjectForeground:
          Color.lerp(
            subjectForeground,
            other.subjectForeground,
            interpolationFactor,
          ) ??
          subjectForeground,
      subjectContainer:
          Color.lerp(
            subjectContainer,
            other.subjectContainer,
            interpolationFactor,
          ) ??
          subjectContainer,
      verbForeground:
          Color.lerp(
            verbForeground,
            other.verbForeground,
            interpolationFactor,
          ) ??
          verbForeground,
      verbContainer:
          Color.lerp(
            verbContainer,
            other.verbContainer,
            interpolationFactor,
          ) ??
          verbContainer,
      objectComplementForeground:
          Color.lerp(
            objectComplementForeground,
            other.objectComplementForeground,
            interpolationFactor,
          ) ??
          objectComplementForeground,
      objectComplementContainer:
          Color.lerp(
            objectComplementContainer,
            other.objectComplementContainer,
            interpolationFactor,
          ) ??
          objectComplementContainer,
      modifierForeground:
          Color.lerp(
            modifierForeground,
            other.modifierForeground,
            interpolationFactor,
          ) ??
          modifierForeground,
      modifierContainer:
          Color.lerp(
            modifierContainer,
            other.modifierContainer,
            interpolationFactor,
          ) ??
          modifierContainer,
    );
  }
}
