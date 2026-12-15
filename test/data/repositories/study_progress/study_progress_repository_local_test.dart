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
  late StudyProgressRepositoryLocal repository;

  setUp(() async {
    database = db.AppDatabase.forTesting(NativeDatabase.memory());
    repository = StudyProgressRepositoryLocal(
      studyProgressLocalService: StudyProgressLocalService(
        studyProgressDao: database.studyProgressDao,
      ),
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

  group('StudyProgressRepositoryLocal', () {
    test('학습 진도 저장, 복습 도래 조회 및 동기화 완료(isDirty=false) 처리를 검증한다', () async {
      final now = DateTime.utc(2026, 12, 1, 12);
      final progress = StudyProgress(
        wordId: 'w_0012',
        stability: 3.1,
        difficulty: 4.5,
        elapsedDays: 0,
        scheduledDays: 3,
        repetitions: 1,
        lapses: 1,
        state: FsrsState.relearning,
        dueAt: now,
        lastReviewedAt: now,
        updatedAt: now,
      );

      final saveResult = await repository.saveProgress(progress);
      switch (saveResult) {
        case Ok():
          break;
        case Error(:final error):
          fail('저장 실패: $error');
      }

      final dueResult = await repository.getDueProgress(asOf: now);
      final dueList = switch (dueResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('복습 도래 조회 실패: $error'),
      };
      expect(dueList, hasLength(1));
      expect(dueList.first.wordId, 'w_0012');

      final markResult = await repository.markAsSynced(<String, DateTime>{
        'w_0012': now,
      });
      switch (markResult) {
        case Ok():
          break;
        case Error(:final error):
          fail('동기화 플래그 갱신 실패: $error');
      }

      final dirtyResult = await repository.getDirtyProgress();
      final dirtyList = switch (dirtyResult) {
        Ok(:final value) => value,
        Error(:final error) => fail('dirty 조회 실패: $error'),
      };
      expect(dirtyList, isEmpty);
    });
  });
}
