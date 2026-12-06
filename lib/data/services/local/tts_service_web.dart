import 'dart:js_interop';

import 'package:k_voca_3000/data/services/local/tts_service.dart';

@JS('window.speechSynthesis')
external _JsSpeechSynthesis? get _speechSynthesis;

extension type _JsSpeechSynthesis._(JSObject _) implements JSObject {
  external void speak(_JsSpeechSynthesisUtterance utterance);
  external void cancel();
  external JSArray<_JsSpeechSynthesisVoice> getVoices();
}

extension type _JsSpeechSynthesisVoice._(JSObject _) implements JSObject {
  external String get name;
  external String get lang;
  external bool get localService;
}

@JS('SpeechSynthesisUtterance')
extension type _JsSpeechSynthesisUtterance._(JSObject _) implements JSObject {
  external factory _JsSpeechSynthesisUtterance(String text);
  external set lang(String value);
  external set rate(double value);
  external set volume(double value);
  external set voice(_JsSpeechSynthesisVoice? value);
}

/// 브라우저 내장 Web Speech API(`window.speechSynthesis`)를 `dart:js_interop`으로
/// 직접 호출하는 웹 전용 [TtsService] 구현체입니다.
///
/// - Chrome 등 일부 브라우저에서 초기 로드 직후 `getVoices()`가 빈 배열을 반환하는
///   비동기 특이사항에 영향을 받지 않도록 `window.speechSynthesis` 기능 존재 여부로
///   가용성을 판별합니다.
/// - macOS Safari/Chrome에서 기본 음성으로 `Whisper` 등 특수 효과 음성이 선택되는
///   문제를 방지하기 위해, 재생 시점에 자연스러운 미국식 영어 표준 음성을 우선 선택합니다.
final class WebSpeechTtsService implements TtsService {
  /// [WebSpeechTtsService] 인스턴스를 생성합니다.
  WebSpeechTtsService();

  static const String _languageCode = 'en-US';
  static const double _speechRate = 0.94;

  /// 플랫폼별 자연스러운 표준 미국식 영어 음성 우선순위 목록.
  static const List<String> _preferredVoiceKeywords = <String>[
    'google us english',
    'samantha',
    'ava',
    'allison',
    'nicky',
    'aaron',
    'alex',
    'microsoft aria',
    'microsoft jenny',
    'microsoft guy',
    'microsoft zira',
    'microsoft david',
  ];

  /// macOS 등에서 발음 학습에 부적합한 특수 효과·노벨티 음성 제외 목록.
  static const List<String> _excludedNoveltyKeywords = <String>[
    'whisper',
    'albert',
    'bad news',
    'bahh',
    'bells',
    'boing',
    'bubbles',
    'cellos',
    'good news',
    'jester',
    'organ',
    'superstar',
    'trinoids',
    'wobble',
    'zarvox',
  ];

  @override
  Future<bool> checkAvailability() async {
    try {
      return _speechSynthesis != null;
    } on Object {
      return false;
    }
  }

  @override
  Future<void> speak(String text) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return;
    }
    final synthesis = _speechSynthesis;
    if (synthesis == null) {
      return;
    }

    try {
      synthesis.cancel();
      final utterance = _JsSpeechSynthesisUtterance(trimmed)
        ..lang = _languageCode
        ..rate = _speechRate
        ..volume = 1.0;

      final preferredVoice = _selectNaturalEnglishVoice(synthesis);
      if (preferredVoice != null) {
        utterance.voice = preferredVoice;
      }
      synthesis.speak(utterance);
    } on Object {
      // 브라우저 정책(자동 재생 차단 등)으로 인한 예외는 학습 흐름을 방해하지 않도록 무시합니다.
    }
  }

  @override
  Future<void> stop() async {
    final synthesis = _speechSynthesis;
    if (synthesis == null) {
      return;
    }
    try {
      synthesis.cancel();
    } on Object {
      // 정지 중 예외는 무시합니다.
    }
  }

  @override
  Future<void> dispose() => stop();

  /// 사용 가능한 브라우저 음성 목록에서 자연스러운 미국식 영어 음성을 우선 선택합니다.
  _JsSpeechSynthesisVoice? _selectNaturalEnglishVoice(
    _JsSpeechSynthesis synthesis,
  ) {
    final voices = synthesis.getVoices().toDart;
    if (voices.isEmpty) {
      return null;
    }

    final englishVoices = voices.where((voice) {
      final normalizedLang = voice.lang.toLowerCase().replaceAll('_', '-');
      return normalizedLang.startsWith('en');
    }).toList();
    if (englishVoices.isEmpty) {
      return null;
    }

    bool isNoveltyVoice(_JsSpeechSynthesisVoice voice) {
      final lowerName = voice.name.toLowerCase();
      return _excludedNoveltyKeywords.any(lowerName.contains);
    }

    final cleanVoices = englishVoices
        .where((voice) => !isNoveltyVoice(voice))
        .toList();
    final candidates = cleanVoices.isNotEmpty ? cleanVoices : englishVoices;

    // 1순위: 검증된 자연스러운 표준 미국식 영어 음성
    for (final keyword in _preferredVoiceKeywords) {
      for (final voice in candidates) {
        if (voice.name.toLowerCase().contains(keyword)) {
          return voice;
        }
      }
    }

    // 2순위: en-US 음성 중 첫 번째 일반 음성
    for (final voice in candidates) {
      final normalizedLang = voice.lang.toLowerCase().replaceAll('_', '-');
      if (normalizedLang.startsWith('en-us')) {
        return voice;
      }
    }

    // 3순위: 기타 영어 음성
    return candidates.first;
  }
}

/// 조건부 임포트 진입점: 웹 브라우저용 [WebSpeechTtsService]를 반환합니다.
TtsService createTtsService() => WebSpeechTtsService();
