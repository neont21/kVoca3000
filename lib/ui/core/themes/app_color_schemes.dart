import 'package:material_ui/material_ui.dart';

/// 케이보카 3000의 Material 3 라이트/다크 [ColorScheme] 정의입니다.
///
/// 장시간 어휘·구문 학습 시 눈의 피로를 줄이는 차분한 학술적 인디고(`primary`),
/// 슬레이트(`secondary`), 청록(`tertiary`) 조화 팔레트를 기준으로 구성합니다.
abstract final class AppColorSchemes {
  static const Color _primarySeedColor = Color(0xFF2B59C3);
  static const Color _secondarySeedColor = Color(0xFF526071);
  static const Color _tertiarySeedColor = Color(0xFF0F766E);

  /// 라이트 모드용 Material 3 [ColorScheme].
  static final ColorScheme light = ColorScheme.fromSeed(
    seedColor: _primarySeedColor,
    secondary: _secondarySeedColor,
    tertiary: _tertiarySeedColor,
    brightness: Brightness.light,
  );

  /// 다크 모드용 Material 3 [ColorScheme].
  static final ColorScheme dark = ColorScheme.fromSeed(
    seedColor: _primarySeedColor,
    secondary: _secondarySeedColor,
    tertiary: _tertiarySeedColor,
    brightness: Brightness.dark,
  );
}
