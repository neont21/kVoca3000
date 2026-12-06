package com.neonsigntrap.k_voca_3000

import android.speech.tts.TextToSpeech
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.Locale

/// Android 내장 `TextToSpeech` 엔진을 Flutter `MethodChannel`에 직접 연결하는 메인 액티비티입니다.
class MainActivity : FlutterActivity() {
  private companion object {
    const val TTS_CHANNEL_NAME = "com.neonsigntrap.k_voca_3000/tts"
    const val SPEECH_RATE = 0.94f
  }

  private var textToSpeech: TextToSpeech? = null
  private var isInitializing = false
  private var isInitialized = false
  private var isEnglishAvailable = false
  private val pendingInitCallbacks = mutableListOf<(Boolean) -> Unit>()

  override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
    super.configureFlutterEngine(flutterEngine)
    MethodChannel(flutterEngine.dartExecutor.binaryMessenger, TTS_CHANNEL_NAME)
      .setMethodCallHandler { call, result ->
        when (call.method) {
          "checkAvailability" -> ensureTtsInitialized { available ->
            result.success(available)
          }
          "speak" -> {
            val text = call.argument<String>("text")?.trim().orEmpty()
            if (text.isEmpty()) {
              result.success(null)
              return@setMethodCallHandler
            }
            ensureTtsInitialized { available ->
              if (available) {
                textToSpeech?.speak(
                  text,
                  TextToSpeech.QUEUE_FLUSH,
                  null,
                  "kvoca_${System.nanoTime()}",
                )
              }
              result.success(null)
            }
          }
          "stop" -> {
            textToSpeech?.stop()
            result.success(null)
          }
          else -> result.notImplemented()
        }
      }
  }

  private fun ensureTtsInitialized(onReady: (Boolean) -> Unit) {
    if (isInitialized) {
      onReady(isEnglishAvailable)
      return
    }
    pendingInitCallbacks.add(onReady)
    if (isInitializing) {
      return
    }
    isInitializing = true

    textToSpeech = TextToSpeech(applicationContext) { status ->
      isInitializing = false
      isInitialized = true
      isEnglishAvailable = if (status == TextToSpeech.SUCCESS) {
        configureEnglishLanguage(textToSpeech)
      } else {
        false
      }
      val callbacks = pendingInitCallbacks.toList()
      pendingInitCallbacks.clear()
      callbacks.forEach { callback -> callback(isEnglishAvailable) }
    }
  }

  private fun configureEnglishLanguage(engine: TextToSpeech?): Boolean {
    if (engine == null) {
      return false
    }
    val preferredLocale = when {
      isLocaleSupported(engine, Locale.US) -> Locale.US
      isLocaleSupported(engine, Locale.ENGLISH) -> Locale.ENGLISH
      else -> null
    } ?: return false

    engine.language = preferredLocale
    engine.setSpeechRate(SPEECH_RATE)
    return true
  }

  private fun isLocaleSupported(engine: TextToSpeech, locale: Locale): Boolean {
    val availability = engine.isLanguageAvailable(locale)
    return availability == TextToSpeech.LANG_AVAILABLE ||
      availability == TextToSpeech.LANG_COUNTRY_AVAILABLE ||
      availability == TextToSpeech.LANG_COUNTRY_VAR_AVAILABLE
  }

  override fun onDestroy() {
    textToSpeech?.stop()
    textToSpeech?.shutdown()
    textToSpeech = null
    isInitialized = false
    isInitializing = false
    isEnglishAvailable = false
    pendingInitCallbacks.clear()
    super.onDestroy()
  }
}
