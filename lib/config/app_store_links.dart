/// 케이보카 3000의 모바일 앱 스토어 링크 및 Android 비공개 테스트 참여 요청 이메일 상수입니다.
abstract final class AppStoreLinks {
  /// iOS · iPadOS App Store 다운로드 URL.
  static final Uri iosAppStore = Uri.parse(
    'https://apps.apple.com/app/id6842353485',
  );

  /// Android 비공개 테스트 참여 요청 수신 이메일 주소.
  static const String supportEmail = 'kvoca3000@neonsigntrap.com';

  /// Android 비공개 테스트 참여 요청 메일의 기본 제목.
  static const String androidTesterRequestSubject =
      '[케이보카 3000] Android 비공개 테스트 참여 요청';

  /// Android 비공개 테스트 참여 요청 메일의 기본 본문.
  ///
  /// 사용자가 Google Play 계정 이메일만 기입해 바로 전송할 수 있도록 구성했습니다.
  static const String androidTesterRequestBody =
      '안녕하세요,\n\n'
      '케이보카 3000 Android 비공개 테스트 참여를 요청합니다.\n\n'
      '• Google Play 계정 이메일: \n';

  /// RFC 6068 퍼센트 인코딩(`%20`) 규칙에 맞춰 Android 테스터 요청 `mailto:` URI를 생성합니다.
  ///
  /// `Uri(queryParameters: ...)`는 공백을 `+`로 인코딩해 일부 메일 클라이언트에서
  /// 제목·본문에 `+` 문자가 그대로 노출되는 문제가 있으므로 `Uri.encodeComponent`를 사용합니다.
  static Uri buildAndroidTesterRequestUri() {
    final encodedSubject = Uri.encodeComponent(androidTesterRequestSubject);
    final encodedBody = Uri.encodeComponent(androidTesterRequestBody);
    return Uri(
      scheme: 'mailto',
      path: supportEmail,
      query: 'subject=$encodedSubject&body=$encodedBody',
    );
  }
}
