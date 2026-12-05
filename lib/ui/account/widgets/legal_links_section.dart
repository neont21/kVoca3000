import 'package:k_voca_3000/config/app_licenses.dart';
import 'package:k_voca_3000/config/legal_links.dart';
import 'package:k_voca_3000/ui/core/themes/app_dimensions.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

/// 이용약관·개인정보 처리방침·고객 지원 외부 웹 문서와 앱 내 오픈소스·데이터 출처
/// 라이선스 화면을 여는 계정 바텀시트 하단 법적 링크 섹션입니다.
final class LegalLinksSection extends StatelessWidget {
  /// [LegalLinksSection] 인스턴스를 생성합니다.
  const LegalLinksSection({super.key, required this.showConsentCaption});

  /// 비로그인 상태에서 로그인 진행 시 약관 동의 안내 문구를 함께 표시할지 여부.
  final bool showConsentCaption;

  Future<void> _openDocument(BuildContext context, Uri uri) async {
    final launched = await launchUrl(
      uri,
      mode: LaunchMode.inAppBrowserView,
      webOnlyWindowName: '_blank',
    );
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('브라우저를 열 수 없습니다. 잠시 후 다시 시도해 주세요.')),
      );
    }
  }

  /// Flutter 표준 [showLicensePage]로 패키지 및 데이터셋 오픈소스 고지 화면을 엽니다.
  Future<void> _openLicensePage(BuildContext context) async {
    AppLicenses.registerDataLicenses();
    final applicationVersion = await AppLicenses.loadApplicationVersion();
    if (!context.mounted) {
      return;
    }
    showLicensePage(
      context: context,
      applicationName: AppLicenses.applicationName,
      applicationVersion: applicationVersion,
      applicationLegalese: AppLicenses.applicationLegalese,
      useRootNavigator: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final linkStyle = ButtonStyle(
      foregroundColor: WidgetStateProperty.resolveWith<Color>((states) {
        if (states.contains(WidgetState.hovered) ||
            states.contains(WidgetState.pressed) ||
            states.contains(WidgetState.focused)) {
          return colorScheme.primary;
        }
        return colorScheme.onSurfaceVariant;
      }),
      overlayColor: const WidgetStatePropertyAll<Color>(Colors.transparent),
      splashFactory: NoSplash.splashFactory,
      textStyle: WidgetStatePropertyAll<TextStyle?>(
        textTheme.labelMedium?.copyWith(decoration: TextDecoration.underline),
      ),
      padding: const WidgetStatePropertyAll<EdgeInsetsGeometry>(
        EdgeInsets.symmetric(horizontal: AppDimensions.spacingSmall),
      ),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (showConsentCaption) ...<Widget>[
          Text(
            '계속 진행하면 이용약관 및 개인정보 처리방침에 동의하게 됩니다.',
            textAlign: TextAlign.center,
            style: textTheme.bodySmall?.copyWith(
              color: colorScheme.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: AppDimensions.spacingExtraSmall),
        ],
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppDimensions.spacingExtraSmall,
          children: <Widget>[
            TextButton(
              onPressed: () =>
                  _openDocument(context, LegalLinks.termsOfService),
              style: linkStyle,
              child: const Text('이용약관'),
            ),
            TextButton(
              onPressed: () => _openDocument(context, LegalLinks.privacyPolicy),
              style: linkStyle,
              child: const Text('개인정보 처리방침'),
            ),
            TextButton(
              onPressed: () => _openDocument(context, LegalLinks.support),
              style: linkStyle,
              child: const Text('고객 지원'),
            ),
            TextButton(
              onPressed: () => _openLicensePage(context),
              style: linkStyle,
              child: const Text('오픈소스 라이선스'),
            ),
          ],
        ),
      ],
    );
  }
}
