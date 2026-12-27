import 'package:flutter/services.dart';
import 'package:k_voca_3000/config/app_store_links.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// 외부 URI 실행 동작을 주입하기 위한 콜백 시그니처입니다.
typedef ExternalUriLauncher =
    Future<bool> Function(
      Uri uri, {
      required LaunchMode mode,
      String? webOnlyWindowName,
    });

/// [WebMobileAppLinks]가 배치되는 화면 폭과 위치에 따른 표시 형태입니다.
enum WebMobileAppLinksLayout {
  /// 데스크톱 웹 확장형 `NavigationRail` 하단 좌측 정렬 목록.
  railExtended,

  /// 태블릿·중간 폭 웹 컴팩트 `NavigationRail` 하단 아이콘 목록.
  railCompact,

  /// 모바일 웹(`NavigationBar` 환경) 홈 최하단 경량 가로 링크 바.
  inlineFooter,
}

/// 웹 버전에서 모바일 앱 다운로드(iOS) 및 Android 비공개 테스트 참여 요청을
/// 시각적 부담 없이 제공하는 경량 링크 위젯입니다.
final class WebMobileAppLinks extends StatelessWidget {
  /// [WebMobileAppLinks] 인스턴스를 생성합니다.
  const WebMobileAppLinks({
    super.key,
    required this.layout,
    ExternalUriLauncher? uriLauncher,
  }) : _uriLauncher = uriLauncher ?? _defaultLaunchUri;

  /// 현재 배치 위치에 맞는 레이아웃 형태.
  final WebMobileAppLinksLayout layout;

  final ExternalUriLauncher _uriLauncher;

  static Future<bool> _defaultLaunchUri(
    Uri uri, {
    required LaunchMode mode,
    String? webOnlyWindowName,
  }) {
    return launchUrl(uri, mode: mode, webOnlyWindowName: webOnlyWindowName);
  }

  Future<void> _openIosAppStore(BuildContext context) async {
    final launched = await _uriLauncher(
      AppStoreLinks.iosAppStore,
      mode: LaunchMode.externalApplication,
      webOnlyWindowName: '_blank',
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('App Store 페이지를 열 수 없습니다. 잠시 후 다시 시도해 주세요.'),
        ),
      );
    }
  }

  Future<void> _requestAndroidTester(BuildContext context) async {
    final mailtoUri = AppStoreLinks.buildAndroidTesterRequestUri();
    final launched = await _uriLauncher(
      mailtoUri,
      mode: LaunchMode.externalApplication,
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text(
            '메일 앱을 열 수 없습니다. ${AppStoreLinks.supportEmail}로 Google Play 계정 이메일을 보내 주세요.',
          ),
          action: SnackBarAction(
            label: '이메일 복사',
            onPressed: () {
              Clipboard.setData(
                const ClipboardData(text: AppStoreLinks.supportEmail),
              );
            },
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final subtleButtonStyle = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused)) {
          return colorScheme.primary;
        }
        return colorScheme.onSurfaceVariant;
      }),
      textStyle: WidgetStatePropertyAll<TextStyle?>(textTheme.labelMedium),
      minimumSize: const WidgetStatePropertyAll<Size>(
        Size(0, AppDimensions.minTouchTargetSize),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: AppDimensions.spacingMedium),
      ),
      alignment: Alignment.centerLeft,
      shape: const WidgetStatePropertyAll<OutlinedBorder>(
        RoundedRectangleBorder(borderRadius: AppDimensions.borderRadiusMedium),
      ),
    );

    return switch (layout) {
      WebMobileAppLinksLayout.railExtended => Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spacingMedium,
          AppDimensions.spacingSmall,
          AppDimensions.spacingMedium,
          AppDimensions.spacingLarge,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spacingMedium,
              ),
              child: Text(
                '모바일 앱',
                style: textTheme.labelSmall?.copyWith(
                  color: colorScheme.onSurfaceVariant,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spacingExtraSmall),
            TextButton.icon(
              onPressed: () => _openIosAppStore(context),
              style: subtleButtonStyle,
              icon: const Icon(Icons.apple, size: 18),
              label: const Text('iOS 앱 다운로드'),
            ),
            TextButton.icon(
              onPressed: () => _requestAndroidTester(context),
              style: subtleButtonStyle,
              icon: const Icon(Icons.android_rounded, size: 18),
              label: const Text('Android 테스터 요청'),
            ),
          ],
        ),
      ),
      WebMobileAppLinksLayout.railCompact => Padding(
        padding: const EdgeInsets.only(bottom: AppDimensions.spacingMedium),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            IconButton(
              onPressed: () => _openIosAppStore(context),
              tooltip: 'iOS App Store 다운로드',
              icon: Icon(Icons.apple, color: colorScheme.onSurfaceVariant),
            ),
            IconButton(
              onPressed: () => _requestAndroidTester(context),
              tooltip: 'Android 테스터 참여 요청',
              icon: Icon(
                Icons.android_rounded,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      ),
      WebMobileAppLinksLayout.inlineFooter => Padding(
        padding: const EdgeInsets.only(top: AppDimensions.spacingSmall),
        child: Wrap(
          alignment: WrapAlignment.center,
          spacing: AppDimensions.spacingSmall,
          runSpacing: AppDimensions.spacingExtraSmall,
          children: <Widget>[
            TextButton.icon(
              onPressed: () => _openIosAppStore(context),
              style: subtleButtonStyle,
              icon: const Icon(Icons.apple, size: 18),
              label: const Text('iOS 앱 다운로드'),
            ),
            TextButton.icon(
              onPressed: () => _requestAndroidTester(context),
              style: subtleButtonStyle,
              icon: const Icon(Icons.android_rounded, size: 18),
              label: const Text('Android 테스터 요청'),
            ),
          ],
        ),
      ),
    };
  }
}
