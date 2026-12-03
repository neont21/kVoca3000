/// 케이보카 3000의 이용약관, 개인정보 처리방침 및 고객 지원 웹 URL 상수 정의입니다.
abstract final class LegalLinks {
  /// 서비스 이용약관 URL.
  static final Uri termsOfService = Uri.parse(
    'https://kvoca3000.neonsigntrap.com/terms.html',
  );

  /// 개인정보 처리방침 URL.
  static final Uri privacyPolicy = Uri.parse(
    'https://kvoca3000.neonsigntrap.com/privacy.html',
  );

  /// 고객 지원 및 FAQ URL.
  static final Uri support = Uri.parse(
    'https://kvoca3000.neonsigntrap.com/support.html',
  );
}
