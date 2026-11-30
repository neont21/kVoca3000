import 'package:drift/drift.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart';
import 'package:k_voca_3000/data/services/local/database/tables/content_versions_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/grammar_sentences_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/sentence_word_links_table.dart';
import 'package:k_voca_3000/data/services/local/database/tables/words_table.dart';

part 'content_sync_dao.g.dart';

/// 정적 어휘·구문 번들의 버전 조회 및 트랜잭션 기반 UPSERT 시딩을 담당하는 DAO입니다.
@DriftAccessor(
  tables: <Type>[ContentVersions, Words, GrammarSentences, SentenceWordLinks],
)
class ContentSyncDao extends DatabaseAccessor<AppDatabase>
    with _$ContentSyncDaoMixin {
  /// [attachedDatabase]에 연결된 [ContentSyncDao]를 생성합니다.
  ContentSyncDao(super.attachedDatabase);

  /// 지정된 [bundleId]의 설치된 번들 버전 메타데이터를 조회합니다.
  Future<ContentVersion?> selectInstalledVersion(String bundleId) {
    return (select(
      contentVersions,
    )..where((version) => version.bundleId.equals(bundleId))).getSingleOrNull();
  }

  /// 단일 트랜잭션 내에서 UPSERT(`DoUpdate`)로 어휘·구문·조인 링크·버전을 반영합니다.
  ///
  /// `Words`와 `GrammarSentences`에 `DELETE`를 수행하지 않으므로
  /// 사용자 학습 기록(`StudyProgressRecords`, `GrammarAttempts`)이 안전하게 보존됩니다.
  Future<void> applyBundleUpsertTransaction({
    required List<WordsCompanion> wordCompanions,
    required List<GrammarSentencesCompanion> sentenceCompanions,
    required List<SentenceWordLinksCompanion> linkCompanions,
    required ContentVersionsCompanion versionCompanion,
  }) async {
    await transaction(() async {
      await batch((batch) {
        for (final companion in wordCompanions) {
          batch.insert(
            words,
            companion,
            onConflict: DoUpdate(
              (oldRow) => WordsCompanion(
                headword: companion.headword,
                level: companion.level,
                variantsJson: companion.variantsJson,
                derivativesJson: companion.derivativesJson,
                phoneticIpa: companion.phoneticIpa,
                sensesJson: companion.sensesJson,
                exampleSentenceId: companion.exampleSentenceId,
              ),
            ),
          );
        }

        for (final companion in sentenceCompanions) {
          batch.insert(
            grammarSentences,
            companion,
            onConflict: DoUpdate(
              (oldRow) => GrammarSentencesCompanion(
                englishText: companion.englishText,
                koreanTranslation: companion.koreanTranslation,
                grammarCategory: companion.grammarCategory,
                curriculumFormId: companion.curriculumFormId,
                curriculumFormName: companion.curriculumFormName,
                recommendedSchoolLevel: companion.recommendedSchoolLevel,
                chunksJson: companion.chunksJson,
                scrambleTokensJson: companion.scrambleTokensJson,
              ),
            ),
          );
        }
      });

      // 정적 조인 링크 테이블은 최신 번들 기준으로 재구성
      await delete(sentenceWordLinks).go();
      await batch((batch) {
        for (final link in linkCompanions) {
          batch.insert(
            sentenceWordLinks,
            link,
            mode: InsertMode.insertOrIgnore,
          );
        }
      });

      await into(contentVersions).insertOnConflictUpdate(versionCompanion);
    });
  }
}
