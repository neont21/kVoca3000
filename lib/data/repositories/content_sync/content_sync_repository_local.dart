import 'package:k_voca_3000/data/repositories/content_sync/content_sync_repository.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';
import 'package:k_voca_3000/data/services/local/content_sync_local_service.dart';
import 'package:k_voca_3000/utils/app_exception.dart';
import 'package:k_voca_3000/utils/result.dart';

/// [ContentSyncLocalService]와 [AssetBundleLoaderService]를 조합한 [ContentSyncRepository] 구현체입니다.
final class ContentSyncRepositoryLocal implements ContentSyncRepository {
  /// [contentSyncLocalService]와 [assetLoader]를 주입받아 [ContentSyncRepositoryLocal]을 생성합니다.
  const ContentSyncRepositoryLocal({
    required this._contentSyncLocalService,
    required this._assetLoader,
  });

  final ContentSyncLocalService _contentSyncLocalService;
  final AssetBundleLoaderService _assetLoader;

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

      if (installed != null &&
          installed.versionCode >= manifest.bundleVersion &&
          installed.sha256Hash == manifest.sha256) {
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
}
