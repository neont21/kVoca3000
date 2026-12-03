import 'package:k_voca_3000/domain/models/study_progress.dart';
import 'package:k_voca_3000/utils/result.dart';

/// 앱 내장 정적 번들 시딩 및 버전 관리를 담당하는 Repository 인터페이스입니다.
abstract interface class ContentSyncRepository {
  /// 로컬 `content_versions`와 내장 `manifest.json` 버전을 비교해 필요 시 시딩합니다.
  ///
  /// 실제로 시딩/갱신이 수행되었으면 `true`, 이미 최신 버전이면 `false`를 반환합니다.
  Future<Result<bool>> seedFromAssetsIfNeeded();

  /// 현재 로컬 DB에 설치된 번들 버전 코드를 조회합니다. 미설치 시 `null`을 반환합니다.
  Future<Result<int?>> getInstalledVersion(String bundleId);

  /// 원격 Storage의 최신 번들 버전을 확인해 더 상위 버전이 있으면 무결성 검증 후 적용합니다.
  ///
  /// 실제로 원격 번들이 적용되었으면 적용된 [BundleManifest]를,
  /// 이미 최신 상태이거나 원격 번들이 없으면 `null`을 반환합니다.
  Future<Result<BundleManifest?>> syncFromRemoteIfNewer();
}
