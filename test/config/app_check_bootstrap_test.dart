import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/config/app_check_bootstrap.dart';

void main() {
  group('AppCheckBootstrap', () {
    test('네이티브 릴리스 모드에서는 Play Integrity와 App Attest(DeviceCheck 폴백)을 선택한다', () async {
      AndroidAppCheckProvider? capturedAndroid;
      AppleAppCheckProvider? capturedApple;
      WebProvider? capturedWeb;

      final activated = await AppCheckBootstrap.activateIfConfigured(
        isWeb: false,
        isReleaseMode: true,
        recaptchaSiteKey: '',
        activator: ({
          providerWeb,
          required providerAndroid,
          required providerApple,
        }) async {
          capturedWeb = providerWeb;
          capturedAndroid = providerAndroid;
          capturedApple = providerApple;
        },
      );

      expect(activated, isTrue);
      expect(capturedWeb, isNull);
      expect(capturedAndroid, isA<AndroidPlayIntegrityProvider>());
      expect(
        capturedApple,
        isA<AppleAppAttestWithDeviceCheckFallbackProvider>(),
      );
    });

    test('네이티브 디버그 모드에서는 Android·Apple Debug 프로바이더를 선택한다', () async {
      AndroidAppCheckProvider? capturedAndroid;
      AppleAppCheckProvider? capturedApple;

      final activated = await AppCheckBootstrap.activateIfConfigured(
        isWeb: false,
        isReleaseMode: false,
        recaptchaSiteKey: '',
        activator: ({
          providerWeb,
          required providerAndroid,
          required providerApple,
        }) async {
          capturedAndroid = providerAndroid;
          capturedApple = providerApple;
        },
      );

      expect(activated, isTrue);
      expect(capturedAndroid, isA<AndroidDebugProvider>());
      expect(capturedApple, isA<AppleDebugProvider>());
    });

    test('웹 환경에서 Fraud Defense(reCAPTCHA Enterprise) 사이트 키가 주입되면 ReCaptchaEnterpriseProvider로 활성화한다', () async {
      WebProvider? capturedWeb;

      final activated = await AppCheckBootstrap.activateIfConfigured(
        isWeb: true,
        isReleaseMode: true,
        recaptchaSiteKey: '  test-site-key-123  ',
        activator: ({
          providerWeb,
          required providerAndroid,
          required providerApple,
        }) async {
          capturedWeb = providerWeb;
        },
      );

      expect(activated, isTrue);
      expect(capturedWeb, isA<ReCaptchaEnterpriseProvider>());
      expect(
        (capturedWeb! as ReCaptchaEnterpriseProvider).siteKey,
        'test-site-key-123',
      );
    });

    test('웹 환경에서 reCAPTCHA 사이트 키가 비어 있으면 활성화를 건너뛴다', () async {
      var callCount = 0;

      final activated = await AppCheckBootstrap.activateIfConfigured(
        isWeb: true,
        isReleaseMode: false,
        recaptchaSiteKey: '   ',
        activator: ({
          providerWeb,
          required providerAndroid,
          required providerApple,
        }) async {
          callCount += 1;
        },
      );

      expect(activated, isFalse);
      expect(callCount, 0);
    });

    test('활성화 중 예외가 발생해도 오프라인 우선 부팅을 막지 않고 false를 반환한다', () async {
      final activated = await AppCheckBootstrap.activateIfConfigured(
        isWeb: false,
        isReleaseMode: true,
        recaptchaSiteKey: '',
        activator: ({
          providerWeb,
          required providerAndroid,
          required providerApple,
        }) async {
          throw StateError('offline');
        },
      );

      expect(activated, isFalse);
    });
  });
}
