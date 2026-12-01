import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:k_voca_3000/data/services/local/asset_bundle_loader_service.dart';

/// 테스트용 인메모리 [AssetBundle] 구현체입니다.
final class FakeAssetBundle extends CachingAssetBundle {
  /// 에셋 경로와 UTF-8 문자열 내용 맵으로 [FakeAssetBundle]을 생성합니다.
  FakeAssetBundle(this._assets);

  /// 기본 어휘·구문 시드 픽스처가 담긴 테스트용 [FakeAssetBundle]을 생성합니다.
  factory FakeAssetBundle.sampleCoreBundle({
    int bundleVersion = 1,
    String? sha256,
  }) {
    final hash = sha256 ?? 'a' * 64;
    return FakeAssetBundle(<String, String>{
      AssetBundleLoaderService.manifestAssetPath: jsonEncode(<String, Object>{
        'bundleId': 'k_voca_3000_core',
        'bundleVersion': bundleVersion,
        'publishedAt': '2026-12-01T00:00:00Z',
        'wordCount': 3000,
        'sentenceCount': 2,
        'sha256': hash,
      }),
      AssetBundleLoaderService.wordsAssetPath: jsonEncode(<Object>[
        <String, Object?>{
          'id': 'w_0012',
          'headword': 'act',
          'level': 'elementary',
          'variants': <String>[],
          'explicitDerivatives': <String>['actual', 'interact'],
          'phoneticIpa': '/ækt/',
          'senses': <Object>[
            <String, String>{
              'partOfSpeech': 'verb',
              'koreanMeaning': '행동하다',
            },
          ],
          'exampleSentenceId': 's_0001',
        },
        <String, Object?>{
          'id': 'w_0500',
          'headword': 'compose',
          'level': 'highSchool',
          'variants': <String>[],
          'explicitDerivatives': <String>[],
          'phoneticIpa': '/kəmˈpoʊz/',
          'senses': <Object>[
            <String, String>{
              'partOfSpeech': 'verb',
              'koreanMeaning': '구성하다',
            },
          ],
          'exampleSentenceId': 's_0002',
        },
      ]),
      AssetBundleLoaderService.sentencesAssetPath: jsonEncode(<Object>[
        <String, Object>{
          'id': 's_0001',
          'englishText': 'Act now.',
          'koreanTranslation': '지금 행동하라.',
          'grammarCategory': 'sentencePatternsAndVoice',
          'curriculumFormId': 10,
          'curriculumFormName': 'Sentence Patterns',
          'recommendedSchoolLevel': 'elementary',
          'linkedWordIds': <String>['w_0012'],
          'chunks': <Object>[
            <String, Object>{
              'startIndex': 0,
              'endIndex': 3,
              'role': 'verb',
              'label': 'V',
              'parenthesized': false,
            },
          ],
          'scrambleTokens': <String>['Act', 'now.'],
        },
        <String, Object>{
          'id': 's_0002',
          'englishText': 'She composed a song.',
          'koreanTranslation': '그녀는 노래를 작곡했다.',
          'grammarCategory': 'tensesAndModals',
          'curriculumFormId': 7,
          'curriculumFormName': 'Tenses',
          'recommendedSchoolLevel': 'high',
          'linkedWordIds': <String>['w_0500'],
          'chunks': <Object>[
            <String, Object>{
              'startIndex': 0,
              'endIndex': 3,
              'role': 'subject',
              'label': 'S',
              'parenthesized': false,
            },
          ],
          'scrambleTokens': <String>['She', 'composed', 'a song.'],
        },
      ]),
    });
  }

  final Map<String, String> _assets;

  @override
  Future<ByteData> load(String key) async {
    final content = _assets[key];
    if (content == null) {
      throw FlutterError('테스트 에셋을 찾을 수 없습니다: $key');
    }
    final bytes = utf8.encode(content);
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}
