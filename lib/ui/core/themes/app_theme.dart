import 'package:material_ui/material_ui.dart';
import 'package:k_voca_3000/ui/core/themes/app_color_schemes.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/app_text_theme.dart';
import 'package:k_voca_3000/ui/core/themes/learning_semantic_theme.dart';
import 'package:k_voca_3000/ui/core/themes/syntax_highlight_theme.dart';

/// 케이보카 3000 애플리케이션의 완전한 Material 3 라이트/다크 [ThemeData] 빌더입니다.
///
/// [AppColorSchemes], [AppTextTheme], [AppDimensions], [SyntaxHighlightTheme],
/// [LearningSemanticTheme]을 조합하고 앱 전반에서 사용되는 모든 핵심 Material 3
/// 컴포넌트 테마를 사전 정의하여 위젯 단위의 스타일 하드코딩을 제거합니다.
abstract final class AppTheme {
  /// 라이트 모드용 Material 3 [ThemeData]를 생성합니다.
  static ThemeData light() => _buildTheme(AppColorSchemes.light);

  /// 다크 모드용 Material 3 [ThemeData]를 생성합니다.
  static ThemeData dark() => _buildTheme(AppColorSchemes.dark);

  static ThemeData _buildTheme(ColorScheme colorScheme) {
    final textTheme = AppTextTheme.build(colorScheme);
    final syntaxTheme = SyntaxHighlightTheme.fromColorScheme(colorScheme);
    final learningTheme = LearningSemanticTheme.fromColorScheme(colorScheme);

    final roundedMediumShape = RoundedRectangleBorder(
      borderRadius: AppDimensions.borderRadiusMedium,
    );
    final roundedLargeShape = RoundedRectangleBorder(
      borderRadius: AppDimensions.borderRadiusLarge,
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      textTheme: textTheme,
      scaffoldBackgroundColor: colorScheme.surface,
      extensions: <ThemeExtension<dynamic>>[syntaxTheme, learningTheme],
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: colorScheme.surface,
        foregroundColor: colorScheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 1,
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: colorScheme.onSurface,
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colorScheme.surfaceContainer,
        indicatorColor: colorScheme.secondaryContainer,
        elevation: 0,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelMedium?.copyWith(
            color: isSelected
                ? colorScheme.onSurface
                : colorScheme.onSurfaceVariant,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected
                ? colorScheme.onSecondaryContainer
                : colorScheme.onSurfaceVariant,
          );
        }),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        margin: EdgeInsets.zero,
        color: colorScheme.surfaceContainerLow,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusLarge,
          side: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidthThin,
          ),
        ),
      ),
      chipTheme: ChipThemeData(
        shape: roundedMediumShape,
        side: BorderSide(
          color: colorScheme.outlineVariant,
          width: AppDimensions.borderWidthThin,
        ),
        backgroundColor: colorScheme.surfaceContainerLow,
        selectedColor: colorScheme.secondaryContainer,
        labelStyle: textTheme.labelLarge,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingMedium,
          vertical: AppDimensions.spacingSmall,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTouchTargetSize,
            AppDimensions.minTouchTargetSize,
          ),
          padding: AppDimensions.buttonPadding,
          shape: roundedMediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTouchTargetSize,
            AppDimensions.minTouchTargetSize,
          ),
          padding: AppDimensions.buttonPadding,
          shape: roundedMediumShape,
          side: BorderSide(
            color: colorScheme.outline,
            width: AppDimensions.borderWidthThin,
          ),
          textStyle: textTheme.labelLarge,
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTouchTargetSize,
            AppDimensions.minTouchTargetSize,
          ),
          padding: AppDimensions.buttonPadding,
          shape: roundedMediumShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(
          minimumSize: const Size(
            AppDimensions.minTouchTargetSize,
            AppDimensions.minTouchTargetSize,
          ),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          shape: WidgetStatePropertyAll(roundedMediumShape),
          textStyle: WidgetStatePropertyAll(textTheme.labelLarge),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colorScheme.surfaceContainerHighest,
        contentPadding: AppDimensions.buttonPadding,
        border: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMedium,
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMedium,
          borderSide: BorderSide(
            color: colorScheme.outlineVariant,
            width: AppDimensions.borderWidthThin,
          ),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: AppDimensions.borderRadiusMedium,
          borderSide: BorderSide(
            color: colorScheme.primary,
            width: AppDimensions.borderWidthFocused,
          ),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: colorScheme.primary,
        linearTrackColor: colorScheme.surfaceContainerHighest,
        linearMinHeight: AppDimensions.spacingSmall,
        borderRadius: AppDimensions.borderRadiusSmall,
      ),
      dividerTheme: DividerThemeData(
        color: colorScheme.outlineVariant,
        thickness: AppDimensions.borderWidthThin,
        space: AppDimensions.spacingLarge,
      ),
      listTileTheme: ListTileThemeData(
        shape: roundedMediumShape,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spacingLarge,
          vertical: AppDimensions.spacingExtraSmall,
        ),
        titleTextStyle: textTheme.bodyLarge?.copyWith(
          color: colorScheme.onSurface,
        ),
        subtitleTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colorScheme.inverseSurface,
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onInverseSurface,
        ),
        shape: roundedMediumShape,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colorScheme.surfaceContainerHigh,
        shape: RoundedRectangleBorder(
          borderRadius: AppDimensions.borderRadiusExtraLarge,
        ),
        titleTextStyle: textTheme.headlineSmall?.copyWith(
          color: colorScheme.onSurface,
        ),
        contentTextStyle: textTheme.bodyMedium?.copyWith(
          color: colorScheme.onSurfaceVariant,
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colorScheme.surfaceContainerLow,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.radiusExtraLarge),
          ),
        ),
        showDragHandle: true,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.onPrimary
              : colorScheme.outline;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          return states.contains(WidgetState.selected)
              ? colorScheme.primary
              : colorScheme.surfaceContainerHighest;
        }),
      ),
      tabBarTheme: TabBarThemeData(
        labelColor: colorScheme.primary,
        unselectedLabelColor: colorScheme.onSurfaceVariant,
        indicatorColor: colorScheme.primary,
        labelStyle: textTheme.labelLarge,
        unselectedLabelStyle: textTheme.labelLarge,
        dividerColor: colorScheme.outlineVariant,
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primaryContainer,
        foregroundColor: colorScheme.onPrimaryContainer,
        shape: roundedLargeShape,
        elevation: 1,
      ),
    );
  }
}
