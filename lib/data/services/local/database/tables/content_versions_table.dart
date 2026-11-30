import 'package:drift/drift.dart';

/// 로컬에 시딩된 정적 어휘·구문 번들 버전을 추적하는 테이블입니다.
class ContentVersions extends Table {
  /// 번들 고유 식별자 (예: `k_voca_3000_core`).
  TextColumn get bundleId => text()();

  /// 단조 증가하는 정수 버전 코드.
  IntColumn get versionCode => integer()();

  /// 번들 무결성 검증용 SHA-256 해시.
  TextColumn get sha256Hash => text()();

  /// 로컬 DB에 설치 완료된 UTC 시각.
  DateTimeColumn get installedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {bundleId};
}
