import 'dart:ui' show DisplayFeatureType;

import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';

/// Material 3 Window Size Class 및 폴더블·대화면 레이아웃 브레이크포인트 상수입니다.
///
/// 하드웨어 기종("폰/태블릿")을 판별하지 않고, 실제 앱 창 가용 너비(`BoxConstraints`)와
/// `MediaQuery.displayFeaturesOf`의 힌지(Hinge) 정보만 기준으로 적응형 레이아웃을 결정합니다.
abstract final class AdaptiveBreakpoints {
  /// 컴팩트(모바일 세로)와 미디엄(폴더블 펼침·태블릿 세로·가로 모드)을 나누는 기준 너비 (600pt).
  static const double medium = 600;

  /// 미디엄(폴더블 펼침·태블릿 세로)과 익스팬디드(대형 태블릿 가로·데스크톱)를 나누는 기준 너비 (1024pt).
  ///
  /// 폴더블 펼침(약 700~900pt)에서는 80pt 컴팩트 NavigationRail을 유지해
  /// 본문 카드 영역을 넉넉하게 확보하고, 1024pt 이상에서만 확장형 사이드바를 사용합니다.
  static const double expanded = 1024;

  /// 플래시카드·퀴즈·구문 끊어 읽기 카드의 가독성 최적 최대 너비 (680pt).
  static const double studyContentMaxWidth = 680;

  /// 홈 2단 대시보드 및 2열 어휘 목록의 최대 너비 (960pt).
  static const double listContentMaxWidth = 960;

  /// 구문 북마크 목록처럼 문장 길이가 가변적인 리스트의 최대 너비 (760pt).
  static const double sentenceListMaxWidth = 760;

  /// 대화면·폴더블에서 모달 바텀시트가 좌우로 과도하게 퍼지지 않도록 제한하는 최대 너비 (560pt).
  static const double bottomSheetMaxWidth = 560;

  /// 접힌 폴더블 커버 화면(약 660pt) 등 세로가 짧은 창에서 컴팩트 수직 여백을 적용하는 기준 높이 (720pt).
  static const double compactHeight = 720;

  /// 폴더블 기기의 수직 힌지(접힘선)가 존재할 경우 힌지 폭 이상의 안전 간격을 반환합니다.
  ///
  /// 힌지가 없는 일반 태블릿·데스크톱에서는 [AppDimensions.spacingLarge]를 반환합니다.
  static double verticalHingeGap(BuildContext context) {
    final displayFeatures = MediaQuery.displayFeaturesOf(context);
    for (final feature in displayFeatures) {
      final isFoldOrHinge =
          feature.type == DisplayFeatureType.hinge ||
          feature.type == DisplayFeatureType.fold;
      final isVerticalSplit = feature.bounds.height > feature.bounds.width;
      if (isFoldOrHinge && isVerticalSplit) {
        final hingeWidth = feature.bounds.width;
        return hingeWidth > AppDimensions.spacingExtraLarge
            ? hingeWidth
            : AppDimensions.spacingExtraLarge;
      }
    }
    return AppDimensions.spacingLarge;
  }
}

/// 대화면·폴더블에서 콘텐츠가 끝없이 늘어지지 않도록 최대 너비([maxWidth])로 중앙 정렬하는 컨테이너입니다.
final class AdaptiveContentContainer extends StatelessWidget {
  /// [AdaptiveContentContainer] 인스턴스를 생성합니다.
  const AdaptiveContentContainer({
    super.key,
    required this.child,
    this.maxWidth = AdaptiveBreakpoints.studyContentMaxWidth,
  });

  /// 제약을 적용할 하위 위젯.
  final Widget child;

  /// 허용할 최대 수평 너비(pt).
  final double maxWidth;

  @override
  Widget build(BuildContext context) {
    // iPhone Duo(접힘/펼침 우측 카메라·상태바) 및 가로 모드 노치/펀치홀 영역을
    // 침범하지 않도록 좌우 SafeArea 인셋을 항상 보장합니다.
    return SafeArea(
      top: false,
      bottom: false,
      child: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: child,
        ),
      ),
    );
  }
}
