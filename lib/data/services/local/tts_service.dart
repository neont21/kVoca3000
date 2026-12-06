import 'package:k_voca_3000/data/services/local/tts_service_native.dart'
    if (dart.library.js_interop) 'package:k_voca_3000/data/services/local/tts_service_web.dart'
    as platform_tts;

/// 온디바이스 영어 발음 재생(TTS)을 추상화하는 로컬 서비스 인터페이스입니다.
abstract interface class TtsService {
  /// 현재 기기 또는 브라우저에서 영어 TTS 재생이 가능한지 확인합니다.
  ///
  /// 최초 1회 확인 후 결과를 캐싱하며, 미지원 환경에서는 예외 대신 `false`를 반환합니다.
  Future<bool> checkAvailability();

  /// 전달된 영어 [text]를 온디바이스 음성 엔진으로 재생합니다.
  ///
  /// 이미 재생 중인 음성이 있으면 즉시 중단한 뒤 새 텍스트를 재생합니다.
  Future<void> speak(String text);

  /// 현재 재생 중인 음성을 즉시 정지합니다.
  Future<void> stop();

  /// 서비스 종료 시 재생 중인 음성을 정리합니다.
  Future<void> dispose();
}

/// 현재 실행 플랫폼(iOS·Android 네이티브 또는 Web Speech API)에 맞는 [TtsService]를 생성합니다.
TtsService createPlatformTtsService() => platform_tts.createTtsService();
