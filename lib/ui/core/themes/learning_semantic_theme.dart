import 'package:material_ui/material_ui.dart';

/// Track 1(FSRS 평점, 교육부 3단계 수준 배지) 및 Track 2(퀴즈 정오답 피드백)의
/// 도메인 시맨틱 색상을 제공하는 [ThemeExtension]입니다.
///
/// 개별 버튼·배지 위젯이 색상을 직접 지정하지 않고
/// `Theme.of(context).extension<LearningSemanticTheme>()!`를 통해 참조하도록 합니다.
@immutable
final class LearningSemanticTheme extends ThemeExtension<LearningSemanticTheme> {
  /// 모든 학습 도메인 시맨틱 색상 토큰을 주입받는 생성자.
  const LearningSemanticTheme({
    required this.ratingAgainForeground,
    required this.ratingAgainContainer,
    required this.ratingHardForeground,
    required this.ratingHardContainer,
    required this.ratingGoodForeground,
    required this.ratingGoodContainer,
    required this.ratingEasyForeground,
    required this.ratingEasyContainer,
    required this.elementaryBadgeForeground,
    required this.elementaryBadgeContainer,
    required this.commonBadgeForeground,
    required this.commonBadgeContainer,
    required this.highSchoolBadgeForeground,
    required this.highSchoolBadgeContainer,
    required this.correctForeground,
    required this.correctContainer,
    required this.incorrectForeground,
    required this.incorrectContainer,
  });

  /// 현재 [colorScheme]의 밝기(라이트/다크)에 조화된 도메인 시맨틱 색상 토큰을 생성합니다.
  factory LearningSemanticTheme.fromColorScheme(ColorScheme colorScheme) {
    final isDark = colorScheme.brightness == Brightness.dark;

    // 경고(Hard) 및 성공(Good/Correct) 역할은 ColorScheme에 기본 슬롯이 없으므로
    // Material 3 톤 규칙에 맞춰 라이트/다크 조화 시드에서 파생합니다.
    final warningScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFFB45309),
      brightness: colorScheme.brightness,
    );
    final successScheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF15803D),
      brightness: colorScheme.brightness,
    );

    return LearningSemanticTheme(
      // FSRS 4단계 평점 버튼
      ratingAgainForeground: colorScheme.onErrorContainer,
      ratingAgainContainer: colorScheme.errorContainer,
      ratingHardForeground: warningScheme.onPrimaryContainer,
      ratingHardContainer: warningScheme.primaryContainer,
      ratingGoodForeground: successScheme.onPrimaryContainer,
      ratingGoodContainer: successScheme.primaryContainer,
      ratingEasyForeground: colorScheme.onPrimaryContainer,
      ratingEasyContainer: colorScheme.primaryContainer,
      // 교육부 [별표 3] 3단계 수준 배지
      elementaryBadgeForeground: successScheme.onPrimaryContainer,
      elementaryBadgeContainer: successScheme.primaryContainer,
      commonBadgeForeground: colorScheme.onPrimaryContainer,
      commonBadgeContainer: colorScheme.primaryContainer,
      highSchoolBadgeForeground: colorScheme.onTertiaryContainer,
      highSchoolBadgeContainer: colorScheme.tertiaryContainer,
      // Track 2 어순 배열 퀴즈 정오답 피드백
      correctForeground: isDark
          ? successScheme.primary
          : successScheme.onPrimaryContainer,
      correctContainer: successScheme.primaryContainer,
      incorrectForeground: colorScheme.onErrorContainer,
      incorrectContainer: colorScheme.errorContainer,
    );
  }

  final Color ratingAgainForeground;
  final Color ratingAgainContainer;
  final Color ratingHardForeground;
  final Color ratingHardContainer;
  final Color ratingGoodForeground;
  final Color ratingGoodContainer;
  final Color ratingEasyForeground;
  final Color ratingEasyContainer;

  final Color elementaryBadgeForeground;
  final Color elementaryBadgeContainer;
  final Color commonBadgeForeground;
  final Color commonBadgeContainer;
  final Color highSchoolBadgeForeground;
  final Color highSchoolBadgeContainer;

  final Color correctForeground;
  final Color correctContainer;
  final Color incorrectForeground;
  final Color incorrectContainer;

  @override
  LearningSemanticTheme copyWith({
    Color? ratingAgainForeground,
    Color? ratingAgainContainer,
    Color? ratingHardForeground,
    Color? ratingHardContainer,
    Color? ratingGoodForeground,
    Color? ratingGoodContainer,
    Color? ratingEasyForeground,
    Color? ratingEasyContainer,
    Color? elementaryBadgeForeground,
    Color? elementaryBadgeContainer,
    Color? commonBadgeForeground,
    Color? commonBadgeContainer,
    Color? highSchoolBadgeForeground,
    Color? highSchoolBadgeContainer,
    Color? correctForeground,
    Color? correctContainer,
    Color? incorrectForeground,
    Color? incorrectContainer,
  }) {
    return LearningSemanticTheme(
      ratingAgainForeground:
          ratingAgainForeground ?? this.ratingAgainForeground,
      ratingAgainContainer: ratingAgainContainer ?? this.ratingAgainContainer,
      ratingHardForeground: ratingHardForeground ?? this.ratingHardForeground,
      ratingHardContainer: ratingHardContainer ?? this.ratingHardContainer,
      ratingGoodForeground: ratingGoodForeground ?? this.ratingGoodForeground,
      ratingGoodContainer: ratingGoodContainer ?? this.ratingGoodContainer,
      ratingEasyForeground: ratingEasyForeground ?? this.ratingEasyForeground,
      ratingEasyContainer: ratingEasyContainer ?? this.ratingEasyContainer,
      elementaryBadgeForeground:
          elementaryBadgeForeground ?? this.elementaryBadgeForeground,
      elementaryBadgeContainer:
          elementaryBadgeContainer ?? this.elementaryBadgeContainer,
      commonBadgeForeground:
          commonBadgeForeground ?? this.commonBadgeForeground,
      commonBadgeContainer: commonBadgeContainer ?? this.commonBadgeContainer,
      highSchoolBadgeForeground:
          highSchoolBadgeForeground ?? this.highSchoolBadgeForeground,
      highSchoolBadgeContainer:
          highSchoolBadgeContainer ?? this.highSchoolBadgeContainer,
      correctForeground: correctForeground ?? this.correctForeground,
      correctContainer: correctContainer ?? this.correctContainer,
      incorrectForeground: incorrectForeground ?? this.incorrectForeground,
      incorrectContainer: incorrectContainer ?? this.incorrectContainer,
    );
  }

  @override
  LearningSemanticTheme lerp(
    covariant ThemeExtension<LearningSemanticTheme>? other,
    double interpolationFactor,
  ) {
    if (other is! LearningSemanticTheme) {
      return this;
    }
    return LearningSemanticTheme(
      ratingAgainForeground: _lerpColor(
        ratingAgainForeground,
        other.ratingAgainForeground,
        interpolationFactor,
      ),
      ratingAgainContainer: _lerpColor(
        ratingAgainContainer,
        other.ratingAgainContainer,
        interpolationFactor,
      ),
      ratingHardForeground: _lerpColor(
        ratingHardForeground,
        other.ratingHardForeground,
        interpolationFactor,
      ),
      ratingHardContainer: _lerpColor(
        ratingHardContainer,
        other.ratingHardContainer,
        interpolationFactor,
      ),
      ratingGoodForeground: _lerpColor(
        ratingGoodForeground,
        other.ratingGoodForeground,
        interpolationFactor,
      ),
      ratingGoodContainer: _lerpColor(
        ratingGoodContainer,
        other.ratingGoodContainer,
        interpolationFactor,
      ),
      ratingEasyForeground: _lerpColor(
        ratingEasyForeground,
        other.ratingEasyForeground,
        interpolationFactor,
      ),
      ratingEasyContainer: _lerpColor(
        ratingEasyContainer,
        other.ratingEasyContainer,
        interpolationFactor,
      ),
      elementaryBadgeForeground: _lerpColor(
        elementaryBadgeForeground,
        other.elementaryBadgeForeground,
        interpolationFactor,
      ),
      elementaryBadgeContainer: _lerpColor(
        elementaryBadgeContainer,
        other.elementaryBadgeContainer,
        interpolationFactor,
      ),
      commonBadgeForeground: _lerpColor(
        commonBadgeForeground,
        other.commonBadgeForeground,
        interpolationFactor,
      ),
      commonBadgeContainer: _lerpColor(
        commonBadgeContainer,
        other.commonBadgeContainer,
        interpolationFactor,
      ),
      highSchoolBadgeForeground: _lerpColor(
        highSchoolBadgeForeground,
        other.highSchoolBadgeForeground,
        interpolationFactor,
      ),
      highSchoolBadgeContainer: _lerpColor(
        highSchoolBadgeContainer,
        other.highSchoolBadgeContainer,
        interpolationFactor,
      ),
      correctForeground: _lerpColor(
        correctForeground,
        other.correctForeground,
        interpolationFactor,
      ),
      correctContainer: _lerpColor(
        correctContainer,
        other.correctContainer,
        interpolationFactor,
      ),
      incorrectForeground: _lerpColor(
        incorrectForeground,
        other.incorrectForeground,
        interpolationFactor,
      ),
      incorrectContainer: _lerpColor(
        incorrectContainer,
        other.incorrectContainer,
        interpolationFactor,
      ),
    );
  }

  static Color _lerpColor(Color first, Color second, double factor) {
    return Color.lerp(first, second, factor) ?? first;
  }
}
