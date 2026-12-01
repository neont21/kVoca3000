import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository_local.dart';
import 'package:k_voca_3000/data/repositories/vocab/vocab_repository_local.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/vocab_local_service.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/result.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

void main() {
  late db.AppDatabase database;
  late VocabRepositoryLocal repository;

  setUp(() async {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    repository = VocabRepositoryLocal(
      vocabLocalService: VocabLocalService(vocabDao: database.vocabDao),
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

  group('VocabRepositoryLocal', () {
    test('수준별 필터링과 수준별 단어 수 집계가 정확히 동작한다', () async {
      final result = await repository.getWordsByLevels({WordLevel.elementary});
      final words = switch (result) {
        Ok(:final value) => value,
        Error(:final error) => fail('수준별 조회 실패: $error'),
      };

      expect(words, hasLength(1));
      expect(words.first.headword, 'act');
      expect(words.first.senses.first.koreanMeaning, '행동하다');

      final countResult = await repository.countWordsByLevel();
      final counts = switch (countResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('집계 실패: $error'),
      };

      expect(counts[WordLevel.elementary], 1);
      expect(counts[WordLevel.common], 0);
      expect(counts[WordLevel.highSchool], 1);
    });

    test('대소문자 구분 없이 표제어를 검색한다', () async {
      final result = await repository.searchWords('COMP');
      final matched = switch (result) {
        Ok(:final value) => value,
        Error(:final error) => fail('검색 실패: $error'),
      };

      expect(matched, hasLength(1));
      expect(matched.first.id, 'w_0500');
    });
  });
}
