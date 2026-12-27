import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/app_store_links.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:k_voca_3000/ui/core/ui/web_mobile_app_links.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

void main() {
  group('WebMobileAppLinks', () {
    testWidgets('railExtended 모드에서 iOS 다운로드와 Android 테스터 요청 URI를 올바르게 실행한다', (
      tester,
    ) async {
      final launchedRequests =
          <({Uri uri, LaunchMode mode, String? webOnlyWindowName})>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: SizedBox(
              width: 240,
              child: WebMobileAppLinks(
                layout: WebMobileAppLinksLayout.railExtended,
                uriLauncher: (uri, {required mode, webOnlyWindowName}) async {
                  launchedRequests.add((
                    uri: uri,
                    mode: mode,
                    webOnlyWindowName: webOnlyWindowName,
                  ));
                  return true;
                },
              ),
            ),
          ),
        ),
      );

      final iosButtonFinder = find.text('iOS 앱 다운로드');
      final androidButtonFinder = find.text('Android 테스터 요청');
      expect(find.text('모바일 앱'), findsOneWidget);
      expect(iosButtonFinder, findsOneWidget);
      expect(androidButtonFinder, findsOneWidget);

      // WCAG 2.1 AA 최소 48dp 터치 영역 검증
      final iosButtonSize = tester.getSize(
        find.ancestor(of: iosButtonFinder, matching: find.byType(TextButton)),
      );
      final androidButtonSize = tester.getSize(
        find.ancestor(
          of: androidButtonFinder,
          matching: find.byType(TextButton),
        ),
      );
      expect(
        iosButtonSize.height,
        greaterThanOrEqualTo(AppDimensions.minTouchTargetSize),
      );
      expect(
        androidButtonSize.height,
        greaterThanOrEqualTo(AppDimensions.minTouchTargetSize),
      );

      await tester.tap(iosButtonFinder);
      await tester.pump();
      expect(launchedRequests, hasLength(1));
      expect(launchedRequests.first.uri, AppStoreLinks.iosAppStore);
      expect(launchedRequests.first.webOnlyWindowName, '_blank');

      await tester.tap(androidButtonFinder);
      await tester.pump();
      expect(launchedRequests, hasLength(2));

      final mailtoUri = launchedRequests.last.uri;
      expect(mailtoUri.scheme, 'mailto');
      expect(mailtoUri.path, AppStoreLinks.supportEmail);
      // RFC 6068 퍼센트 인코딩 확인: 공백이 '+'로 치환되지 않아야 합니다.
      expect(mailtoUri.query, isNot(contains('+')));
      expect(
        mailtoUri.queryParameters['subject'],
        AppStoreLinks.androidTesterRequestSubject,
      );
      expect(
        mailtoUri.queryParameters['body'],
        contains('Google Play 계정 이메일:'),
      );
    });

    testWidgets('railCompact 모드에서 툴팁이 달린 아이콘 버튼으로 두 링크를 실행한다', (tester) async {
      final launchedUris = <Uri>[];

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: WebMobileAppLinks(
              layout: WebMobileAppLinksLayout.railCompact,
              uriLauncher: (uri, {required mode, webOnlyWindowName}) async {
                launchedUris.add(uri);
                return true;
              },
            ),
          ),
        ),
      );

      await tester.tap(find.byTooltip('iOS App Store 다운로드'));
      await tester.pump();
      await tester.tap(find.byTooltip('Android 테스터 참여 요청'));
      await tester.pump();

      expect(launchedUris, hasLength(2));
      expect(launchedUris.first, AppStoreLinks.iosAppStore);
      expect(launchedUris.last.scheme, 'mailto');
    });

    testWidgets('inlineFooter 모드에서 메일 앱 실행 실패 시 이메일 복사 SnackBar 폴백을 표시한다', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: WebMobileAppLinks(
              layout: WebMobileAppLinksLayout.inlineFooter,
              uriLauncher: (uri, {required mode, webOnlyWindowName}) async =>
                  false,
            ),
          ),
        ),
      );

      await tester.tap(find.text('Android 테스터 요청'));
      await tester.pump();

      expect(find.textContaining(AppStoreLinks.supportEmail), findsOneWidget);
      expect(find.text('이메일 복사'), findsOneWidget);
    });

    testWidgets('실제 NavigationRail(extended·compact) trailingAtBottom에서 레이아웃 오류 없이 렌더링된다', (
      tester,
    ) async {
      for (final isExtended in const <bool>[true, false]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.light(),
            home: Scaffold(
              body: Row(
                children: <Widget>[
                  NavigationRail(
                    selectedIndex: 0,
                    extended: isExtended,
                    labelType: isExtended
                        ? NavigationRailLabelType.none
                        : NavigationRailLabelType.all,
                    trailingAtBottom: true,
                    trailing: WebMobileAppLinks(
                      layout: isExtended
                          ? WebMobileAppLinksLayout.railExtended
                          : WebMobileAppLinksLayout.railCompact,
                    ),
                    destinations: const <NavigationRailDestination>[
                      NavigationRailDestination(
                        icon: Icon(Icons.home_outlined),
                        label: Text('홈'),
                      ),
                      NavigationRailDestination(
                        icon: Icon(Icons.style_outlined),
                        label: Text('단어 학습'),
                      ),
                    ],
                  ),
                  const Expanded(child: SizedBox.expand()),
                ],
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }
    });
  });
}
