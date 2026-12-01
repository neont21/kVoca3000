import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// 앱에 내장된 정적 JSON 번들(`assets/data/`)을 읽어 도메인 모델로 역직렬화하는 서비스입니다.
///
/// 플랫폼 원시 예외(`FlutterError`, `FormatException`, `TypeError`)를 경계에서 즉시
/// [AssetBundleNotFoundException] 또는 [AssetBundleCorruptedException]으로 변환합니다.
final class AssetBundleLoaderService {
  /// [assetBundle]이 생략되면 Flutter 기본 [rootBundle]을 사용합니다.
  AssetBundleLoaderService({AssetBundle? assetBundle})
    : _assetBundle = assetBundle ?? rootBundle;

  /// 정적 번들 매니페스트 에셋 경로.
  static const String manifestAssetPath = 'assets/data/manifest.json';

  /// 3,000단어 정적 번들 에셋 경로.
  static const String wordsAssetPath = 'assets/data/words_3000.json';

  /// 구문·문법 예문 정적 번들 에셋 경로.
  static const String sentencesAssetPath = 'assets/data/grammar_sentences.json';

  final AssetBundle _assetBundle;

  /// 내장 번들의 [BundleManifest]를 로드합니다.
  Future<BundleManifest> loadManifest() {
    return _loadAndParse(
      manifestAssetPath,
      (rawText) => BundleManifest.fromJson(
        jsonDecode(rawText) as Map<String, dynamic>,
      ),
    );
  }

  /// 내장 번들의 3,000단어 [Word] 목록을 로드합니다.
  Future<List<Word>> loadWords() {
    return _loadAndParse(
      wordsAssetPath,
      (rawText) => (jsonDecode(rawText) as List<Object?>)
          .map((item) => Word.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  /// 내장 번들의 [GrammarSentence] 목록을 로드합니다.
  Future<List<GrammarSentence>> loadGrammarSentences() {
    return _loadAndParse(
      sentencesAssetPath,
      (rawText) => (jsonDecode(rawText) as List<Object?>)
          .map((item) => GrammarSentence.fromJson(item as Map<String, dynamic>))
          .toList(growable: false),
    );
  }

  Future<T> _loadAndParse<T>(
    String assetPath,
    T Function(String rawText) parser,
  ) async {
    try {
      final rawText = await _assetBundle.loadString(assetPath);
      return parser(rawText);
    } on FlutterError catch (error) {
      throw AssetBundleNotFoundException(assetPath: assetPath, cause: error);
    } on FormatException catch (error) {
      throw AssetBundleCorruptedException(assetPath: assetPath, cause: error);
    } on TypeError catch (error) {
      throw AssetBundleCorruptedException(assetPath: assetPath, cause: error);
    }
  }
}
