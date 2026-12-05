import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/app_licenses.dart';
import 'package:k_voca_3000/ui/account/widgets/legal_links_section.dart';
import 'package:k_voca_3000/ui/core/themes/app_theme.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

void main() {
  group('LegalLinksSection', () {
    testWidgets('비로그인 상태에서 약관 동의 안내와 오픈소스 라이선스 버튼을 표시한다', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: LegalLinksSection(showConsentCaption: true),
          ),
        ),
      );

      expect(
        find.text('계속 진행하면 이용약관 및 개인정보 처리방침에 동의하게 됩니다.'),
        findsOneWidget,
      );
      expect(find.text('이용약관'), findsOneWidget);
      expect(find.text('개인정보 처리방침'), findsOneWidget);
      expect(find.text('고객 지원'), findsOneWidget);
      expect(find.text('오픈소스 라이선스'), findsOneWidget);
    });

    testWidgets('로그인 상태에서는 동의 안내 문구를 숨기고 오픈소스 라이선스 버튼은 유지한다', (
      tester,
    ) async {
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: LegalLinksSection(showConsentCaption: false),
          ),
        ),
      );

      expect(
        find.text('계속 진행하면 이용약관 및 개인정보 처리방침에 동의하게 됩니다.'),
        findsNothing,
      );
      expect(find.text('오픈소스 라이선스'), findsOneWidget);
    });

    testWidgets('오픈소스 라이선스 버튼 탭 시 LicensePage가 열리고 동적 앱 버전과 데이터 출처가 표시된다', (
      tester,
    ) async {
      PackageInfo.setMockInitialValues(
        appName: AppLicenses.applicationName,
        packageName: 'com.neonsigntrap.k_voca_3000',
        version: '1.2.3',
        buildNumber: '4',
        buildSignature: '',
      );

      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: const Scaffold(
            body: LegalLinksSection(showConsentCaption: false),
          ),
        ),
      );

      await tester.tap(find.text('오픈소스 라이선스'));
      await tester.pumpAndSettle();

      expect(find.byType(LicensePage), findsOneWidget);
      expect(find.text(AppLicenses.applicationName), findsOneWidget);
      expect(find.text('1.2.3 (4)'), findsOneWidget);
      expect(
        find.text(AppLicenses.dataAttributions.first.packageName),
        findsOneWidget,
      );
    });
  });
}
