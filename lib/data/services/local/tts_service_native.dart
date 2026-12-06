import 'package:flutter/services.dart';
import 'package:k_voca_3000/data/services/local/tts_service.dart';

/// iOS(`AVSpeechSynthesizer`) 및 Android(`TextToSpeech`)와 직접 통신하는 경량 [TtsService] 구현체입니다.
///
/// 서드파티 플러그인 없이 OS 내장 음성 엔진을 `MethodChannel`로 호출하여
/// Swift Package Manager 및 Android Gradle Plugin 9 경고를 원천 차단합니다.
final class MethodChannelTtsService implements TtsService {
  /// [MethodChannelTtsService] 인스턴스를 생성합니다.
  MethodChannelTtsService({MethodChannel? channel})
    : _channel = channel ?? defaultChannel;

  /// 네이티브 iOS/Android 브리지와 공유하는 MethodChannel 이름.
  static const String channelName = 'com.neonsigntrap.k_voca_3000/tts';

  /// 기본 MethodChannel 인스턴스.
  static const MethodChannel defaultChannel = MethodChannel(channelName);

  final MethodChannel _channel;
  bool? _cachedAvailability;

  @override
  Future<bool> checkAvailability() async {
    final cached = _cachedAvailability;
    if (cached != null) {
      return cached;
    }

    try {
      final result = await _channel.invokeMethod<bool>('checkAvailability');
      final isAvailable = result ?? false;
      _cachedAvailability = isAvailable;
      return isAvailable;
    } on MissingPluginException {
      _cachedAvailability = false;
      return false;
    } on PlatformException {
      _cachedAvailability = false;
      return false;
    } on AssertionError {
      _cachedAvailability = false;
      return false;
    } on Exception {
      _cachedAvailability = false;
      return false;
    }
  }

  @override
  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final isAvailable = await checkAvailability();
    if (!isAvailable) {
      return;
    }

    try {
      await _channel.invokeMethod<void>('speak', <String, Object>{
        'text': trimmed,
      });
    } on MissingPluginException {
      _cachedAvailability = false;
    } on PlatformException {
      // 기기 TTS 엔진 일시 오류는 학습 흐름을 방해하지 않도록 조용히 무시합니다.
    } on Exception {
      // 예기치 않은 런타임 오류는 조용히 무시합니다.
    }
  }

  @override
  Future<void> stop() async {
    if (_cachedAvailability != true) {
      return;
    }
    try {
      await _channel.invokeMethod<void>('stop');
    } on MissingPluginException {
      _cachedAvailability = false;
    } on PlatformException {
      // 정지 중 플랫폼 오류는 무시합니다.
    } on Exception {
      // 정지 중 예외는 무시합니다.
    }
  }

  @override
  Future<void> dispose() => stop();
}

/// 조건부 임포트 진입점: 모바일/데스크톱 네이티브용 [MethodChannelTtsService]를 반환합니다.
TtsService createTtsService() => MethodChannelTtsService();
