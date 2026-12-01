import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/database/daos/content_sync_dao.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';

/// 로컬 DB에 설치된 정적 번들 버전 요약 정보입니다.
final class InstalledBundleVersion {
  /// [InstalledBundleVersion] 인스턴스를 생성합니다.
  const InstalledBundleVersion({
    required this.bundleId,
    required this.versionCode,
    required this.sha256Hash,
  });

  /// 번들 고유 식별자.
  final String bundleId;

  /// 설치된 버전 코드.
  final int versionCode;

  /// 설치된 번들의 SHA-256 해시.
  final String sha256Hash;
}

/// [ContentSyncDao]를 감싸 정적 번들의 Drift Companion 직렬화, UPSERT 적용 및
/// 예외 정규화를 전담하는 로컬 서비스입니다.
final class ContentSyncLocalService {
  /// [contentSyncDao]를 주입받아 [ContentSyncLocalService]를 생성합니다.
  const ContentSyncLocalService({required this._contentSyncDao});

  final ContentSyncDao _contentSyncDao;

  /// 지정된 [bundleId]의 설치된 버전 정보를 조회합니다.
  Future<InstalledBundleVersion?> fetchInstalledVersion(String bundleId) {
    return _guardDatabase('fetchInstalledVersion', () async {
      final row = await _contentSyncDao.selectInstalledVersion(bundleId);
      if (row == null) {
        return null;
      }
      return InstalledBundleVersion(
        bundleId: row.bundleId,
        versionCode: row.versionCode,
        sha256Hash: row.sha256Hash,
      );
    });
  }

  /// 도메인 모델 번들을 Drift Companion으로 직렬화해 단일 UPSERT 트랜잭션으로 반영합니다.
  Future<void> applyBundle({
    required BundleManifest manifest,
    required List<Word> words,
    required List<GrammarSentence> sentences,
  }) {
    return _guardDatabase('applyBundle', () async {
      final wordCompanions = words
          .map(
            (word) => db.WordsCompanion.insert(
              id: word.id,
              headword: word.headword,
              level: word.level.name,
              variantsJson: Value(jsonEncode(word.variants)),
              derivativesJson: Value(jsonEncode(word.explicitDerivatives)),
              phoneticIpa: Value(word.phoneticIpa),
              sensesJson: Value(
                jsonEncode(word.senses.map((sense) => sense.toJson()).toList()),
              ),
              exampleSentenceId: Value(word.exampleSentenceId),
            ),
          )
          .toList(growable: false);

      final sentenceCompanions = sentences
          .map(
            (sentence) => db.GrammarSentencesCompanion.insert(
              id: sentence.id,
              englishText: sentence.englishText,
              koreanTranslation: sentence.koreanTranslation,
              grammarCategory: sentence.grammarCategory.name,
              curriculumFormId: sentence.curriculumFormId,
              curriculumFormName: sentence.curriculumFormName,
              recommendedSchoolLevel: sentence.recommendedSchoolLevel.name,
              chunksJson: Value(
                jsonEncode(
                  sentence.chunks.map((chunk) => chunk.toJson()).toList(),
                ),
              ),
              scrambleTokensJson: Value(jsonEncode(sentence.scrambleTokens)),
            ),
          )
          .toList(growable: false);

      final linkCompanions = <db.SentenceWordLinksCompanion>[
        for (final sentence in sentences)
          for (final wordId in sentence.linkedWordIds)
            db.SentenceWordLinksCompanion.insert(
              sentenceId: sentence.id,
              wordId: wordId,
            ),
      ];

      final versionCompanion = db.ContentVersionsCompanion.insert(
        bundleId: manifest.bundleId,
        versionCode: manifest.bundleVersion,
        sha256Hash: manifest.sha256,
        installedAt: DateTime.now().toUtc(),
      );

      await _contentSyncDao.applyBundleUpsertTransaction(
        wordCompanions: wordCompanions,
        sentenceCompanions: sentenceCompanions,
        linkCompanions: linkCompanions,
        versionCompanion: versionCompanion,
      );
    });
  }

  Future<T> _guardDatabase<T>(
    String operation,
    Future<T> Function() action,
  ) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on Exception catch (error) {
      throw LocalDatabaseException(operation: operation, cause: error);
    }
  }
}
