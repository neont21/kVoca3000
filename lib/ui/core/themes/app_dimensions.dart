import 'package:material_ui/material_ui.dart';

/// 케이보카 3000 전체 UI에서 공용으로 사용하는 간격, 곡률, 테두리 및 터치 영역 상수입니다.
///
/// 위젯 내부에 `EdgeInsets.all(16)`이나 `BorderRadius.circular(12)` 같은
/// 매직 넘버를 하드코딩하지 않고 이 클래스의 명명된 상수를 참조합니다.
abstract final class AppDimensions {
  /// 초소형 간격 (4pt) — 배지 내부, 아이콘-텍스트 미세 여백.
  static const double spacingExtraSmall = 4;

  /// 소형 간격 (8pt) — 칩 간격, 연관 요소 간 여백.
  static const double spacingSmall = 8;

  /// 중형 간격 (12pt) — 카드 내부 섹션 구분, 버튼 간격.
  static const double spacingMedium = 12;

  /// 기본 간격 (16pt) — 화면 좌우 기본 여백, 카드 내부 패딩.
  static const double spacingLarge = 16;

  /// 대형 간격 (24pt) — 주요 섹션 간 구분 여백.
  static const double spacingExtraLarge = 24;

  /// 초대형 간격 (32pt) — 플래시카드 상하 여유 공간, 빈 상태 뷰 여백.
  static const double spacingDoubleExtraLarge = 32;

  /// 초소형 모서리 곡률 (4pt) — 학습 잔디 히트맵 셀.
  static const double radiusExtraSmall = 4;

  /// 소형 모서리 곡률 (8pt) — 인라인 구문 하이라이트 배지.
  static const double radiusSmall = 8;

  /// 중형 모서리 곡률 (12pt) — 버튼, 칩, 입력 필드.
  static const double radiusMedium = 12;

  /// 대형 모서리 곡률 (16pt) — 기본 카드, 리스트 컨테이너.
  static const double radiusLarge = 16;

  /// 초대형 모서리 곡률 (24pt) — 플래시카드, 바텀시트, 다이얼로그.
  static const double radiusExtraLarge = 24;

  /// 얇은 테두리 두께 (1pt) — 카드 및 아웃라인 버튼 기본 경계선.
  static const double borderWidthThin = 1;

  /// 강조 테두리 두께 (2pt) — 포커스 입력 필드, 선택 상태 강조선.
  static const double borderWidthFocused = 2;

  /// Material 3 및 WCAG 접근성 권장 최소 터치 영역 크기 (48pt).
  static const double minTouchTargetSize = 48;

  /// 화면 기본 수평·수직 패딩.
  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: spacingLarge,
    vertical: spacingMedium,
  );

  /// 일반 카드 내부 기본 패딩.
  static const EdgeInsets cardPadding = EdgeInsets.all(spacingLarge);

  /// 플래시카드 및 구문 학습 카드 내부 패딩.
  static const EdgeInsets studyCardPadding = EdgeInsets.all(spacingExtraLarge);

  /// 기본 버튼 내부 패딩.
  static const EdgeInsets buttonPadding = EdgeInsets.symmetric(
    horizontal: spacingLarge,
    vertical: spacingMedium,
  );

  /// 기본 BorderRadius 프리셋.
  static const BorderRadius borderRadiusExtraSmall = BorderRadius.all(
    Radius.circular(radiusExtraSmall),
  );
  static const BorderRadius borderRadiusSmall = BorderRadius.all(
    Radius.circular(radiusSmall),
  );
  static const BorderRadius borderRadiusMedium = BorderRadius.all(
    Radius.circular(radiusMedium),
  );
  static const BorderRadius borderRadiusLarge = BorderRadius.all(
    Radius.circular(radiusLarge),
  );
  static const BorderRadius borderRadiusExtraLarge = BorderRadius.all(
    Radius.circular(radiusExtraLarge),
  );
}
