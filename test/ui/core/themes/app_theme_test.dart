import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/themes/syntax_highlight_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  group('AppTheme & ThemeExtensions', () {
    test('라이트/다크 테마 모두 SyntaxHighlightTheme 확장을 포함한다', () {
      final lightSyntax = AppTheme.light().extension<SyntaxHighlightTheme>();
      final darkSyntax = AppTheme.dark().extension<SyntaxHighlightTheme>();

      expect(lightSyntax, isNotNull);
      expect(darkSyntax, isNotNull);
      expect(lightSyntax!.subjectContainer, isNot(darkSyntax!.subjectContainer));
    });

    test('SyntaxHighlightTheme.lerp가 중간 보간 값을 올바르게 반환한다', () {
      final lightSyntax = AppTheme.light().extension<SyntaxHighlightTheme>()!;
      final darkSyntax = AppTheme.dark().extension<SyntaxHighlightTheme>()!;

      final interpolated = lightSyntax.lerp(darkSyntax, 0.5);
      expect(
        interpolated.subjectContainer,
        Color.lerp(lightSyntax.subjectContainer, darkSyntax.subjectContainer, 0.5),
      );
    });

    test('라이트/다크 테마 모두 LearningSemanticTheme과 커스텀 TextTheme을 포함한다', () {
      final lightTheme = AppTheme.light();
      final darkTheme = AppTheme.dark();

      final lightLearning = lightTheme.extension<LearningSemanticTheme>();
      final darkLearning = darkTheme.extension<LearningSemanticTheme>();

      expect(lightLearning, isNotNull);
      expect(darkLearning, isNotNull);
      expect(
        lightLearning!.ratingGoodContainer,
        isNot(darkLearning!.ratingGoodContainer),
      );
      expect(lightTheme.textTheme.titleMedium?.height, 1.6);
    });
  });
}
