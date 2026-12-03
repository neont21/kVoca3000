import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository_local.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/local/database/app_database.dart' as db;
import 'package:k_voca_3000/data/services/local/study_progress_local_service.dart';
import 'package:k_voca_3000/data/services/remote/firebase_remote_content_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/grammar_sentence.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/domain/models/word.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

import '../../../testing/fakes/fake_asset_bundle.dart';

final class _FakeRemoteContentService implements RemoteContentService {
  BundleManifest? latestManifest;
  RemoteContentBundle? latestBundle;
  AppException? nextDownloadError;
  int downloadCallCount = 0;

  @override
  Future<BundleManifest?> fetchLatestManifest() async => latestManifest;

  @override
  Future<RemoteContentBundle> downloadLatestBundle() async {
    downloadCallCount += 1;
    if (nextDownloadError != null) {
      throw nextDownloadError!;
    }
    return latestBundle!;
  }
}

void main() {
  test('computeCombinedSha256가 실제 내장 assets/data/manifest.json 해시와 정확히 일치한다', () async {
    final manifestJson =
        jsonDecode(await File('assets/data/manifest.json').readAsString())
            as Map<String, dynamic>;
    final wordsBytes = await File('assets/data/words_3000.json').readAsBytes();
    final sentencesBytes = await File(
      'assets/data/grammar_sentences.json',
    ).readAsBytes();

    final computed = FirebaseRemoteContentService.computeCombinedSha256(
      wordsBytes: wordsBytes,
      sentencesBytes: sentencesBytes,
    );

    expect(computed, manifestJson['sha256']);
  });

  test('원격 번들 버전이 로컬보다 높으면 UPSERT로 갱신하고 기존 사용자 학습 진도를 보존한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final localSyncService = ContentSyncLocalService(
      contentSyncDao: testDatabase.contentSyncDao,
    );
    final fakeRemote = _FakeRemoteContentService();
    final repository = ContentSyncRepositoryLocal(
      contentSyncLocalService: localSyncService,
      assetLoader: AssetBundleLoaderService(
        assetBundle: FakeAssetBundle.sampleCoreBundle(),
      ),
      remoteContentService: fakeRemote,
    );

    // 1. 내장 v1 시딩 및 사용자 진도 1건 기록
    await repository.seedFromAssetsIfNeeded();
    final progressService = StudyProgressLocalService(
      studyProgressDao: testDatabase.studyProgressDao,
    );
    await progressService.saveProgress(
      StudyProgress(
        wordId: 'w_0012',
        stability: 6.0,
        difficulty: 4.5,
        elapsedDays: 2,
        scheduledDays: 7,
        repetitions: 3,
        lapses: 0,
        state: FsrsState.review,
        dueAt: DateTime.utc(2026, 12, 10),
        updatedAt: DateTime.utc(2026, 12, 3),
        isDirty: true,
      ),
    );

    // 2. 원격 버전이 동일(v1)하면 다운로드를 건너뜁니다.
    fakeRemote.latestManifest = BundleManifest(
      bundleId: 'k_voca_3000_core',
      bundleVersion: 1,
      publishedAt: DateTime.utc(2026, 12, 3),
      wordCount: 2,
      sentenceCount: 2,
      sha256: 'same-v1',
    );
    final skipResult = await repository.syncFromRemoteIfNewer();
    switch (skipResult) {
      case Ok(:final value):
        expect(value, isNull);
      case Error(:final error):
        fail('예상치 못한 오류: $error');
    }
    expect(fakeRemote.downloadCallCount, 0);

    // 3. 원격 버전이 v2로 올라가면 다운로드 후 UPSERT 적용 + 기존 진도 보존 + 안내 문구 반환
    final v2Manifest = BundleManifest(
      bundleId: 'k_voca_3000_core',
      bundleVersion: 2,
      publishedAt: DateTime.utc(2026, 12, 3, 12),
      wordCount: 2,
      sentenceCount: 0,
      sha256: 'v2-sha',
      updateNotice: '구문·문법 학습 예문이 20개 추가되었습니다.',
    );
    fakeRemote
      ..latestManifest = v2Manifest
      ..latestBundle = RemoteContentBundle(
        manifest: v2Manifest,
        words: const <Word>[
          Word(
            id: 'w_0012',
            headword: 'act',
            level: WordLevel.elementary,
            senses: <WordSense>[
              WordSense(partOfSpeech: '동사', koreanMeaning: '행동하다, 연기하다'),
            ],
          ),
          Word(
            id: 'w_0500',
            headword: 'compose',
            level: WordLevel.highSchool,
            senses: <WordSense>[
              WordSense(partOfSpeech: '동사', koreanMeaning: '구성하다, 작곡하다'),
            ],
          ),
        ],
        sentences: const <GrammarSentence>[],
      );

    final applyResult = await repository.syncFromRemoteIfNewer();
    switch (applyResult) {
      case Ok(:final value):
        expect(value, isNotNull);
        expect(value!.bundleVersion, 2);
        expect(value.updateNotice, '구문·문법 학습 예문이 20개 추가되었습니다.');
      case Error(:final error):
        fail('원격 번들 적용 실패: $error');
    }
    expect(fakeRemote.downloadCallCount, 1);

    final installedVersion = await repository.getInstalledVersion(
      'k_voca_3000_core',
    );
    switch (installedVersion) {
      case Ok(:final value):
        expect(value, 2);
      case Error(:final error):
        fail('버전 조회 실패: $error');
    }

    // 기존 FSRS 진도(repetitions=3)가 유실되지 않고 보존되어야 합니다.
    final preserved = await progressService.fetchByWordId('w_0012');
    expect(preserved?.repetitions, 3);
  });

  test('원격 번들 무결성 검증 실패 시 로컬 버전을 건드리지 않고 Error를 반환한다', () async {
    final testDatabase = db.AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(testDatabase.close);

    final fakeRemote = _FakeRemoteContentService()
      ..latestManifest = BundleManifest(
        bundleId: 'k_voca_3000_core',
        bundleVersion: 99,
        publishedAt: DateTime.utc(2026, 12, 3),
        wordCount: 3000,
        sentenceCount: 1370,
        sha256: 'tampered',
      )
      ..nextDownloadError = const RemoteServiceException(
        userMessage: '원격 학습 번들의 무결성 검증(SHA-256)에 실패했습니다.',
      );

    final repository = ContentSyncRepositoryLocal(
      contentSyncLocalService: ContentSyncLocalService(
        contentSyncDao: testDatabase.contentSyncDao,
      ),
      assetLoader: AssetBundleLoaderService(
        assetBundle: FakeAssetBundle.sampleCoreBundle(),
      ),
      remoteContentService: fakeRemote,
    );

    await repository.seedFromAssetsIfNeeded();

    final result = await repository.syncFromRemoteIfNewer();
    switch (result) {
      case Ok():
        fail('무결성 오류가 발생해야 합니다.');
      case Error(:final error):
        expect(error, isA<RemoteServiceException>());
    }

    final installedVersion = await repository.getInstalledVersion(
      'k_voca_3000_core',
    );
    switch (installedVersion) {
      case Ok(:final value):
        expect(value, 1);
      case Error(:final error):
        fail('버전 조회 실패: $error');
    }
  });
}
