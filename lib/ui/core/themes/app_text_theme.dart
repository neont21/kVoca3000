import 'package:material_ui/material_ui.dart';

/// 영어 표제어, IPA 발음기호, 구문 끊어 읽기 예문 및 한국어 번역 가독성에 맞춰
/// Material 3 15단계 타이포그래피 스케일을 사전 정의합니다.
///
/// - `displaySmall` / `headlineLarge`: Track 1 플래시카드 영어 표제어
/// - `titleLarge` / `titleMedium`: Track 2 구문 예문 (끊어 읽기 괄호·배지 겹침 방지를 위해
///   넉넉한 행간 `height: 1.55 ~ 1.6` 적용)
/// - `bodyLarge` / `bodyMedium`: 한국어 핵심 뜻 및 번역문
/// - `labelLarge` / `labelSmall`: 품사, 학교급, 문법 카테고리, S/V/O/C 배지
abstract final class AppTextTheme {
  /// 주어진 [colorScheme]의 `onSurface` 색상을 반영한 완전한 [TextTheme]을 생성합니다.
  static TextTheme build(ColorScheme colorScheme) {
    final baseTheme = Typography.material2021().black.apply(
      bodyColor: colorScheme.onSurface,
      displayColor: colorScheme.onSurface,
    );

    return baseTheme.copyWith(
      displayLarge: baseTheme.displayLarge?.copyWith(
        fontSize: 44,
        fontWeight: FontWeight.w700,
        height: 1.18,
        letterSpacing: -0.5,
      ),
      displayMedium: baseTheme.displayMedium?.copyWith(
        fontSize: 36,
        fontWeight: FontWeight.w700,
        height: 1.22,
        letterSpacing: -0.25,
      ),
      displaySmall: baseTheme.displaySmall?.copyWith(
        fontSize: 32,
        fontWeight: FontWeight.w700,
        height: 1.25,
        letterSpacing: -0.2,
      ),
      headlineLarge: baseTheme.headlineLarge?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w700,
        height: 1.28,
      ),
      headlineMedium: baseTheme.headlineMedium?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w600,
        height: 1.32,
      ),
      headlineSmall: baseTheme.headlineSmall?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.35,
      ),
      titleLarge: baseTheme.titleLarge?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w600,
        height: 1.55,
      ),
      titleMedium: baseTheme.titleMedium?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w600,
        height: 1.6,
        letterSpacing: 0.1,
      ),
      titleSmall: baseTheme.titleSmall?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.45,
        letterSpacing: 0.1,
      ),
      bodyLarge: baseTheme.bodyLarge?.copyWith(
        fontSize: 16,
        fontWeight: FontWeight.w400,
        height: 1.55,
        letterSpacing: 0.15,
      ),
      bodyMedium: baseTheme.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.5,
        letterSpacing: 0.15,
      ),
      bodySmall: baseTheme.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.45,
        letterSpacing: 0.2,
      ),
      labelLarge: baseTheme.labelLarge?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w600,
        height: 1.35,
        letterSpacing: 0.1,
      ),
      labelMedium: baseTheme.labelMedium?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        height: 1.3,
        letterSpacing: 0.3,
      ),
      labelSmall: baseTheme.labelSmall?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        height: 1.25,
        letterSpacing: 0.4,
      ),
    );
  }
}
