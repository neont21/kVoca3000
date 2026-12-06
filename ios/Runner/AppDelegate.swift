import AVFoundation
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
  private let ttsHandler = OnDeviceTtsHandler()

  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }

  func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
    GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
    ttsHandler.register(with: engineBridge.applicationRegistrar.messenger())
  }
}

/// iOS 내장 `AVSpeechSynthesizer`를 Flutter `MethodChannel`에 연결하는 온디바이스 영어 TTS 핸들러입니다.
private final class OnDeviceTtsHandler {
  private static let channelName = "com.neonsigntrap.k_voca_3000/tts"

  private let synthesizer = AVSpeechSynthesizer()
  private var isAudioSessionConfigured = false

  func register(with messenger: FlutterBinaryMessenger) {
    let channel = FlutterMethodChannel(name: Self.channelName, binaryMessenger: messenger)
    channel.setMethodCallHandler { [weak self] call, result in
      guard let self else {
        result(false)
        return
      }
      switch call.method {
      case "checkAvailability":
        result(self.resolveEnglishVoice() != nil)
      case "speak":
        guard
          let arguments = call.arguments as? [String: Any],
          let text = arguments["text"] as? String
        else {
          result(nil)
          return
        }
        self.speak(text)
        result(nil)
      case "stop":
        self.stop()
        result(nil)
      default:
        result(FlutterMethodNotImplemented)
      }
    }
  }

  private func resolveEnglishVoice() -> AVSpeechSynthesisVoice? {
    return AVSpeechSynthesisVoice(language: "en-US")
      ?? AVSpeechSynthesisVoice(language: "en")
  }

  private func configureAudioSessionIfNeeded() {
    guard !isAudioSessionConfigured else { return }
    do {
      let audioSession = AVAudioSession.sharedInstance()
      try audioSession.setCategory(.playback, mode: .spokenAudio, options: [.mixWithOthers])
      try audioSession.setActive(true)
      isAudioSessionConfigured = true
    } catch {
      // 오디오 세션 구성 실패 시에도 시스템 기본 세션으로 발음 재생을 시도합니다.
    }
  }

  private func speak(_ text: String) {
    let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
    guard !trimmed.isEmpty, let voice = resolveEnglishVoice() else { return }
    configureAudioSessionIfNeeded()
    if synthesizer.isSpeaking {
      synthesizer.stopSpeaking(at: .immediate)
    }
    let utterance = AVSpeechUtterance(string: trimmed)
    utterance.voice = voice
    utterance.rate = AVSpeechUtteranceDefaultSpeechRate * 0.92
    utterance.volume = 1.0
    synthesizer.speak(utterance)
  }

  private func stop() {
    if synthesizer.isSpeaking {
      synthesizer.stopSpeaking(at: .immediate)
    }
  }
}
