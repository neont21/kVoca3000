import 'package:flutter/foundation.dart';
import 'package:package_info_plus/package_info_plus.dart';

/// 앱 내부 라이선스 고지 화면([LicensePage])에 등록되는 데이터셋·알고리즘 출처 항목입니다.
@immutable
final class DataLicenseAttribution {
  /// [DataLicenseAttribution] 인스턴스를 생성합니다.
  const DataLicenseAttribution({
    required this.packageName,
    required this.licenseText,
  });

  /// `LicensePage` 목록에 표시될 데이터셋 또는 알고리즘 이름.
  final String packageName;

  /// 저작권, 출처 URL, 라이선스 및 가공 여부를 포함한 고지 본문.
  final String licenseText;
}

/// 케이보카 3000의 앱 메타데이터와 오픈 라이선스 데이터셋·알고리즘 고지를 관리합니다.
///
/// 앱 시작 시 [registerDataLicenses]를 호출하면 Flutter 표준 [LicenseRegistry]에
/// 공공 원문 및 오픈 라이선스 데이터셋 출처가 함께 등록되어, `showLicensePage` 한 화면에서
/// Dart/Flutter 패키지 라이선스와 데이터 출처를 통합 확인할 수 있습니다.
abstract final class AppLicenses {
  /// `showLicensePage` 상단에 표시할 앱 이름.
  static const String applicationName = '케이보카 3000';

  /// `showLicensePage` 하단에 표시할 앱 저작권 고지 문구.
  static const String applicationLegalese =
      '© 2026 K-Voca 3000. All rights reserved.';

  /// 플랫폼 패키지 메타데이터(`pubspec.yaml`의 `version`)에서 현재 앱 버전을 조회합니다.
  ///
  /// 빌드 번호가 존재하면 `1.0.0 (1)` 형식으로 반환하며, 플랫폼 조회에 실패하면 `null`을 반환합니다.
  static Future<String?> loadApplicationVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      final version = packageInfo.version.trim();
      if (version.isEmpty) {
        return null;
      }
      final buildNumber = packageInfo.buildNumber.trim();
      return buildNumber.isEmpty ? version : '$version ($buildNumber)';
    } on Exception {
      return null;
    }
  }

  /// 정적 어휘·구문 번들 및 학습 알고리즘에 활용된 데이터셋·오픈소스 출처 목록.
  static const List<DataLicenseAttribution> dataAttributions =
      <DataLicenseAttribution>[
        DataLicenseAttribution(
          packageName: '교육부 2022 개정 영어과 교육과정 (별표 3 · 별표 4)',
          licenseText: '''
출처: 대한민국 교육부 고시 제2022-33호 [별책 14] 《영어과 교육과정》
URL: https://www.moe.go.kr/boardCnts/viewRenew.do?boardID=141&lev=0&boardSeq=93458
라이선스: 공공 원문 (대한민국 저작권법 제7조 보호받지 못하는 저작물)

가공 내역:
[별표 3] 기본 어휘 3,000단어 목록과 [별표 4] 의사소통에 필요한 언어 형식 40개 범주를 PDF 원문에서 구조화하여 추출했습니다.
''',
        ),
        DataLicenseAttribution(
          packageName: 'Wiktionary / Kaikki.org (어휘 뜻풀이 · IPA)',
          licenseText: '''
출처: Wiktionary contributors (https://www.wiktionary.org/) via Kaikki.org (https://kaikki.org/)
라이선스: Creative Commons Attribution-ShareAlike 4.0 International (CC BY-SA 4.0) / 3.0 & GNU Free Documentation License (GFDL)
라이선스 전문: https://creativecommons.org/licenses/by-sa/4.0/

가공 내역:
한국어·영어 위키낱말사전 추출 JSONL에서 2022 개정 교육과정 3,000단어의 품사, 핵심 뜻풀이 및 미국식 IPA 발음기호를 추출하고 학습 목적에 맞게 정제·전수 검수했습니다.
Wiktionary에서 파생된 어휘 데이터 부분은 CC BY-SA 4.0 조건을 따릅니다.
''',
        ),
        DataLicenseAttribution(
          packageName: 'Tatoeba (영-한 병렬 예문 코퍼스)',
          licenseText: '''
출처: Tatoeba contributors (https://tatoeba.org/)
라이선스: Creative Commons Attribution 2.0 France (CC BY 2.0 FR)
라이선스 전문: https://creativecommons.org/licenses/by/2.0/fr/

가공 내역:
Tatoeba 영-한 병렬 문장 코퍼스에서 2022 개정 교육과정 3,000단어 어휘 통제율 100%를 만족하는 예문만 필터링·가공하여 구문 및 어휘 예문 풀에 반영했습니다.
''',
        ),
        DataLicenseAttribution(
          packageName: 'open-dict-data/ipa-dict (미국식 IPA 폴백)',
          licenseText: '''
출처: https://github.com/open-dict-data/ipa-dict (en_US.txt)
라이선스: MIT License
라이선스 전문: https://opensource.org/license/mit

가공 내역:
Wiktionary에서 미국식 IPA 발음기호가 누락된 표제어를 보완하기 위한 폴백 사전으로 사용했습니다.
''',
        ),
        DataLicenseAttribution(
          packageName: 'spaCy (en_core_web_sm 의존 구문 분석)',
          licenseText: '''
출처: Explosion AI — spaCy (https://spacy.io/) / en_core_web_sm
라이선스: MIT License
라이선스 전문: https://opensource.org/license/mit

가공 내역:
오프라인 데이터 파이프라인에서 문장 성분(주어·동사·목적어/보어·수식어구) 끊어 읽기 청크 초안을 생성하는 데 사용했으며, 생성 결과는 수동 검수를 거쳤습니다.
''',
        ),
        DataLicenseAttribution(
          packageName: 'FSRS-5 (open-spaced-repetition)',
          licenseText: '''
출처: Jarrett Ye — open-spaced-repetition/fsrs4anki (https://github.com/open-spaced-repetition/fsrs4anki)
라이선스: MIT License
라이선스 전문: https://opensource.org/license/mit

가공 내역:
FSRS-5 간격 반복 스케줄링 알고리즘과 기본 가중치 모델을 Dart 도메인 유스케이스로 구현하여 단어 복습 주기 계산에 적용했습니다.
''',
        ),
      ];

  static bool _isRegistered = false;

  /// 데이터셋·알고리즘 라이선스 고지를 Flutter [LicenseRegistry]에 1회만 등록합니다.
  ///
  /// 중복 호출 시에도 항목이 중복 등록되지 않도록 멱등(idempotent)하게 동작합니다.
  static void registerDataLicenses() {
    if (_isRegistered) {
      return;
    }
    _isRegistered = true;

    LicenseRegistry.addLicense(() {
      final entries = dataAttributions.map(
        (attribution) => LicenseEntryWithLineBreaks(
          <String>[attribution.packageName],
          attribution.licenseText.trim(),
        ),
      );
      return Stream<LicenseEntry>.fromIterable(entries);
    });
  }
}
