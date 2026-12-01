import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository_local.dart';
import 'package:k_voca_3000/data/repositories/grammar/grammar_repository_local.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/grammar_local_service.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

void main() {
  late db.AppDatabase database;
  late GrammarRepositoryLocal repository;

  setUp(() async {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    repository = GrammarRepositoryLocal(
      grammarLocalService: GrammarLocalService(grammarDao: database.grammarDao),
    );

    final syncRepository = ContentSyncRepositoryLocal(
      contentSyncLocalService: ContentSyncLocalService(
        contentSyncDao: database.contentSyncDao,
      ),
      assetLoader: AssetBundleLoaderService(
        assetBundle: FakeAssetBundle.sampleCoreBundle(),
      ),
    );
    await syncRepository.seedFromAssetsIfNeeded();
  });

  tearDown(() async {
    await database.close();
  });

  group('GrammarRepositoryLocal', () {
    test('Track 1 단어 ID와 연결된 구문을 조인 조회한다', () async {
      final result = await repository.getSentencesLinkedToWords(
        wordIds: {'w_0012'},
      );
      final sentences = switch (result) {
        Ok(:final value) => value,
        Error(:final error) => fail('연계 구문 조회 실패: $error'),
      };

      expect(sentences, hasLength(1));
      expect(sentences.first.id, 's_0001');
      expect(sentences.first.linkedWordIds, contains('w_0012'));
    });

    test('8대 문법 카테고리 필터링 및 풀이 기록 UPSERT가 정상 동작한다', () async {
      final filterResult = await repository.getSentencesByCategories({
        GrammarCategory.tensesAndModals,
      });
      final sentences = switch (filterResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('카테고리 조회 실패: $error'),
      };
      expect(sentences, hasLength(1));
      expect(sentences.first.id, 's_0002');

      final now = DateTime.utc(2026, 12, 1, 12);
      final saveResult = await repository.saveAttempt(
        GrammarAttempt(
          sentenceId: 's_0002',
          isCorrect: false,
          wrongCount: 1,
          lastAttemptedAt: now,
          updatedAt: now,
        ),
      );
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          fail('풀이 기록 저장 실패: $error');
      }

      final attemptsResult = await repository.getAllAttemptsBySentenceId();
      final attempts = switch (attemptsResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('풀이 기록 조회 실패: $error'),
      };
      expect(attempts['s_0002']?.wrongCount, 1);
      expect(attempts['s_0002']?.isDirty, isTrue);
    });
  });
}
