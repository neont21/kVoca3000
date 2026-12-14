import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/data/services/remote/remote_services.dart';
import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [ContentSyncLocalService], [AssetBundleLoaderService] 및 [RemoteContentService]를
/// 조합한 [ContentSyncRepository] 구현체입니다.
final class ContentSyncRepositoryLocal implements ContentSyncRepository {
  /// 로컬 시딩 서비스·에셋 로더 및 선택적 원격 콘텐츠 서비스를 주입받아 생성합니다.
  const ContentSyncRepositoryLocal({
    required this._contentSyncLocalService,
    required this._assetLoader,
    this._remoteContentService = const NoOpRemoteContentService(),
  });

  final ContentSyncLocalService _contentSyncLocalService;
  final AssetBundleLoaderService _assetLoader;
  final RemoteContentService _remoteContentService;

  @override
  Future<Result<int?>> getInstalledVersion(String bundleId) async {
    try {
      final installed = await _contentSyncLocalService.fetchInstalledVersion(
        bundleId,
      );
      return Result.ok(installed?.versionCode);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<bool>> seedFromAssetsIfNeeded() async {
    try {
      final manifest = await _assetLoader.loadManifest();
      final installed = await _contentSyncLocalService.fetchInstalledVersion(
        manifest.bundleId,
      );

      // 원격 번들 등으로 이미 더 높은 버전이 설치되어 있으면 해시와 무관하게 다운그레이드를 방지합니다.
      // 동일 버전인 경우에만 SHA-256 해시 불일치 시 내장 에셋으로 재시딩합니다.
      final isAlreadyNewerVersion =
          installed != null && installed.versionCode > manifest.bundleVersion;
      final isSameVersionAndHash =
          installed != null &&
          installed.versionCode == manifest.bundleVersion &&
          installed.sha256Hash == manifest.sha256;
      if (isAlreadyNewerVersion || isSameVersionAndHash) {
        return const Result.ok(false);
      }

      final words = await _assetLoader.loadWords();
      final sentences = await _assetLoader.loadGrammarSentences();

      await _contentSyncLocalService.applyBundle(
        manifest: manifest,
        words: words,
        sentences: sentences,
      );
      return const Result.ok(true);
    } on AssetBundleNotFoundException {
      // 정적 번들 에셋이 아직 배치되지 않은 경우에만 복구 가능한 상태로 간주하고 시딩을 건너뜁니다.
      return const Result.ok(false);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }

  @override
  Future<Result<BundleManifest?>> syncFromRemoteIfNewer() async {
    try {
      final remoteManifest = await _remoteContentService.fetchLatestManifest();
      if (remoteManifest == null) {
        return const Result.ok(null);
      }

      final installed = await _contentSyncLocalService.fetchInstalledVersion(
        remoteManifest.bundleId,
      );
      if (installed != null &&
          installed.versionCode >= remoteManifest.bundleVersion) {
        return const Result.ok(null);
      }

      final remoteBundle = await _remoteContentService.downloadLatestBundle();
      await _contentSyncLocalService.applyBundle(
        manifest: remoteBundle.manifest,
        words: remoteBundle.words,
        sentences: remoteBundle.sentences,
      );
      return Result.ok(remoteBundle.manifest);
    } on AppException catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    } on Exception catch (error, stackTrace) {
      return Result.error(error, stackTrace);
    }
  }
}
