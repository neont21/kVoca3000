import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// Firebase Storage의 `bundles/latest/` 경로에서 정적 어휘·구문 학습 번들을
/// 조회·다운로드하고 SHA-256 무결성을 검증하는 [RemoteContentService] 구현체입니다.
final class FirebaseRemoteContentService implements RemoteContentService {
  /// [storage] 인스턴스를 주입받아 [FirebaseRemoteContentService]를 생성합니다.
  FirebaseRemoteContentService({FirebaseStorage? storage})
    : _storage = storage ?? FirebaseStorage.instance;

  final FirebaseStorage _storage;

  /// Firebase Storage 최신 번들 디렉터리 경로.
  static const String latestBundlePrefix = 'bundles/latest';

  static const int _maxManifestBytes = 64 * 1024;
  static const int _maxPayloadBytes = 16 * 1024 * 1024;

  /// Python 번들 파이프라인(`build_bundle.py`)과 동일한 규칙으로
  /// `words_3000.json + '\n' + grammar_sentences.json`의 SHA-256 16진수 해시를 계산합니다.
  static String computeCombinedSha256({
    required Uint8List wordsBytes,
    required Uint8List sentencesBytes,
  }) {
    final combined = Uint8List(wordsBytes.length + 1 + sentencesBytes.length);
    combined.setRange(0, wordsBytes.length, wordsBytes);
    combined[wordsBytes.length] = 0x0A; // UTF-8 '\n'
    combined.setRange(wordsBytes.length + 1, combined.length, sentencesBytes);
    return sha256.convert(combined).toString();
  }

  @override
  Future<BundleManifest?> fetchLatestManifest() async {
    try {
      final bytes = await _storage
          .ref('$latestBundlePrefix/manifest.json')
          .getData(_maxManifestBytes);
      if (bytes == null) {
        return null;
      }
      final rawText = utf8.decode(bytes);
      return BundleManifest.fromJson(
        jsonDecode(rawText) as Map<String, dynamic>,
      );
    } on FirebaseException catch (error) {
      // 원격 번들이 아직 업로드되지 않은 초기 운영 환경에서는 오류 대신 미존재로 처리합니다.
      if (error.code == 'object-not-found') {
        return null;
      }
      throw RemoteServiceException(
        userMessage: '원격 학습 번들 버전을 확인하는 중 오류가 발생했습니다.',
        cause: error,
      );
    } on FormatException catch (error) {
      throw RemoteServiceException(
        userMessage: '원격 매니페스트 형식이 올바르지 않습니다.',
        cause: error,
      );
    } on TypeError catch (error) {
      throw RemoteServiceException(
        userMessage: '원격 매니페스트 스키마가 올바르지 않습니다.',
        cause: error,
      );
    }
  }

  @override
  Future<RemoteContentBundle> downloadLatestBundle() async {
    try {
      final manifest = await fetchLatestManifest();
      if (manifest == null) {
        throw const RemoteServiceException(
          userMessage: '원격 학습 번들 매니페스트를 찾을 수 없습니다.',
        );
      }

      final wordsBytes = await _storage
          .ref('$latestBundlePrefix/words_3000.json')
          .getData(_maxPayloadBytes);
      final sentencesBytes = await _storage
          .ref('$latestBundlePrefix/grammar_sentences.json')
          .getData(_maxPayloadBytes);
      if (wordsBytes == null || sentencesBytes == null) {
        throw const RemoteServiceException(
          userMessage: '원격 학습 번들 페이로드가 비어 있습니다.',
        );
      }

      final actualSha256 = computeCombinedSha256(
        wordsBytes: wordsBytes,
        sentencesBytes: sentencesBytes,
      );
      if (actualSha256.toLowerCase() != manifest.sha256.toLowerCase()) {
        throw const RemoteServiceException(
          userMessage: '원격 학습 번들의 무결성 검증(SHA-256)에 실패했습니다.',
        );
      }

      final words = (jsonDecode(utf8.decode(wordsBytes)) as List<Object?>)
          .map((item) => Word.fromJson(item as Map<String, dynamic>))
          .toList(growable: false);
      final sentences =
          (jsonDecode(utf8.decode(sentencesBytes)) as List<Object?>)
              .map(
                (item) =>
                    GrammarSentence.fromJson(item as Map<String, dynamic>),
              )
              .toList(growable: false);

      if (words.length != manifest.wordCount ||
          sentences.length != manifest.sentenceCount) {
        throw const RemoteServiceException(
          userMessage: '원격 학습 번들의 항목 수가 매니페스트와 일치하지 않습니다.',
        );
      }

      return RemoteContentBundle(
        manifest: manifest,
        words: words,
        sentences: sentences,
      );
    } on AppException {
      rethrow;
    } on FirebaseException catch (error) {
      throw RemoteServiceException(
        userMessage: '원격 학습 번들을 다운로드하는 중 오류가 발생했습니다.',
        cause: error,
      );
    } on FormatException catch (error) {
      throw RemoteServiceException(
        userMessage: '원격 학습 번들 JSON 파싱에 실패했습니다.',
        cause: error,
      );
    } on TypeError catch (error) {
      throw RemoteServiceException(
        userMessage: '원격 학습 번들 스키마가 올바르지 않습니다.',
        cause: error,
      );
    }
  }
}
