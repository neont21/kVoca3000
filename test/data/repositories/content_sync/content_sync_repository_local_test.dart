import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository_local.dart';
import 'package:k_voca_3000/data/repositories/study_progress/study_progress_repository_local.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/study_progress_local_service.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

void main() {
  late db.AppDatabase database;

  setUp(() {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  group('ContentSyncRepositoryLocal', () {
    test('최초 시딩 수행 후 동일 버전 재시딩은 건너뛴다', () async {
      final syncRepository = ContentSyncRepositoryLocal(
        contentSyncLocalService: ContentSyncLocalService(
          contentSyncDao: database.contentSyncDao,
        ),
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(),
        ),
      );

      final first = await syncRepository.seedFromAssetsIfNeeded();
      final didFirstSeed = switch (first) {
        Ok(:final value) => value,
        Error(:final error) => fail('초기 시딩 실패: $error'),
      };
      expect(didFirstSeed, isTrue);

      final second = await syncRepository.seedFromAssetsIfNeeded();
      final didSecondSeed = switch (second) {
        Ok(:final value) => value,
        Error(:final error) => fail('재시딩 확인 실패: $error'),
      };
      expect(didSecondSeed, isFalse);
    });

    test('상위 버전 번들 업데이트 시 UPSERT로 사용자 학습 기록이 보존된다', () async {
      final contentSyncLocalService = ContentSyncLocalService(
        contentSyncDao: database.contentSyncDao,
      );
      final version1Sync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 1,
            sha256: 'a' * 64,
          ),
        ),
      );
      await version1Sync.seedFromAssetsIfNeeded();

      final progressRepository = StudyProgressRepositoryLocal(
        studyProgressLocalService: StudyProgressLocalService(
          studyProgressDao: database.studyProgressDao,
        ),
      );
      final now = DateTime.utc(2026, 12, 1, 12);
      await progressRepository.saveProgress(
        StudyProgress(
          wordId: 'w_0012',
          stability: 5.0,
          difficulty: 4.0,
          elapsedDays: 1,
          scheduledDays: 5,
          repetitions: 2,
          lapses: 0,
          state: FsrsState.review,
          dueAt: now.add(const Duration(days: 5)),
          lastReviewedAt: now,
          updatedAt: now,
        ),
      );

      final version2Sync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 2,
            sha256: 'b' * 64,
          ),
        ),
      );
      final upgradeResult = await version2Sync.seedFromAssetsIfNeeded();
      final didUpgrade = switch (upgradeResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('번들 업데이트 실패: $error'),
      };
      expect(didUpgrade, isTrue);

      // 번들 업그레이드 이후에도 기존 학습 기록이 손실 없이 유지되어야 함
      final progressResult = await progressRepository.getProgressByWordId(
        'w_0012',
      );
      final preserved = switch (progressResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('학습 기록 재조회 실패: $error'),
      };
      expect(preserved, isNotNull);
      expect(preserved!.repetitions, 2);
    });

    test('이미 상위 버전 번들(v2)이 설치되어 있으면 하위 내장 에셋(v1)으로 다운그레이드하지 않는다', () async {
      final contentSyncLocalService = ContentSyncLocalService(
        contentSyncDao: database.contentSyncDao,
      );

      // 1) 원격 업데이트 등으로 v2(해시 b*64)가 이미 설치된 상태
      final version2Sync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 2,
            sha256: 'b' * 64,
          ),
        ),
      );
      await version2Sync.seedFromAssetsIfNeeded();

      // 2) 앱 재시작 시 내장 에셋 v1(해시 a*64)로 시딩을 시도해도 건너뛰어야 함
      final version1Sync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 1,
            sha256: 'a' * 64,
          ),
        ),
      );
      final downgradeResult = await version1Sync.seedFromAssetsIfNeeded();
      final didDowngrade = switch (downgradeResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('다운그레이드 방지 확인 실패: $error'),
      };
      expect(didDowngrade, isFalse);

      // 설치 버전은 그대로 v2로 유지되어야 함
      final installedVersionResult = await version1Sync.getInstalledVersion(
        'k_voca_3000_core',
      );
      final installedVersion = switch (installedVersionResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('설치 버전 조회 실패: $error'),
      };
      expect(installedVersion, 2);
    });

    test('동일 버전이라도 해시가 다르면 내장 에셋으로 재시딩한다', () async {
      final contentSyncLocalService = ContentSyncLocalService(
        contentSyncDao: database.contentSyncDao,
      );

      final initialSync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 1,
            sha256: 'a' * 64,
          ),
        ),
      );
      await initialSync.seedFromAssetsIfNeeded();

      final modifiedSameVersionSync = ContentSyncRepositoryLocal(
        contentSyncLocalService: contentSyncLocalService,
        assetLoader: AssetBundleLoaderService(
          assetBundle: FakeAssetBundle.sampleCoreBundle(
            bundleVersion: 1,
            sha256: 'c' * 64,
          ),
        ),
      );
      final reseedResult = await modifiedSameVersionSync
          .seedFromAssetsIfNeeded();
      final didReseed = switch (reseedResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('동일 버전 해시 변경 재시딩 실패: $error'),
      };
      expect(didReseed, isTrue);
    });
  });
}
