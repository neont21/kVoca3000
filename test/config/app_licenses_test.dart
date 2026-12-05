import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/app_licenses.dart';

void main() {
  group('AppLicenses', () {
    test('registerDataLicenses가 모든 데이터셋 출처를 LicenseRegistry에 1회만 등록한다', () async {
      AppLicenses.registerDataLicenses();
      AppLicenses.registerDataLicenses();

      final entries = await LicenseRegistry.licenses.toList();

      for (final attribution in AppLicenses.dataAttributions) {
        final matchedEntries = entries
            .where((entry) => entry.packages.contains(attribution.packageName))
            .toList();
        expect(
          matchedEntries,
          hasLength(1),
          reason: '${attribution.packageName} 항목은 중복 없이 정확히 1회 등록되어야 합니다.',
        );
      }
    });
  });
}
