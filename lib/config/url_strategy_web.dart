import 'package:flutter_web_plugins/url_strategy.dart';

/// 웹 플랫폼에서 해시(`/#`) 대신 클린 Path URL(`/vocab`, `/grammar` 등)을 사용하도록 설정합니다.
void configurePlatformUrlStrategy() {
  usePathUrlStrategy();
}
