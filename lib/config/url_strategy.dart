import 'package:k_voca_3000/config/url_strategy_stub.dart'
    if (dart.library.js_interop) 'package:k_voca_3000/config/url_strategy_web.dart'
    as url_strategy;

/// 웹 환경에서 해시(`/#`) 없는 Path 기반 URL 전략을 활성화합니다.
///
/// 모바일·데스크톱 네이티브 환경에서는 아무 작업도 수행하지 않습니다.
void configureUrlStrategy() => url_strategy.configurePlatformUrlStrategy();
