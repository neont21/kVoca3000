import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/data/services/local/tts_service_native.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const testChannel = MethodChannel('com.neonsigntrap.k_voca_3000/tts_test');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(testChannel, null);
  });

  group('MethodChannelTtsService', () {
    test('네이티브가 true를 반환하면 가용성을 캐싱하고 speak·stop을 전달한다', () async {
      final recordedCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(testChannel, (methodCall) async {
            recordedCalls.add(methodCall);
            if (methodCall.method == 'checkAvailability') {
              return true;
            }
            return null;
          });

      final service = MethodChannelTtsService(channel: testChannel);

      expect(await service.checkAvailability(), isTrue);
      expect(await service.checkAvailability(), isTrue);
      await service.speak('  apple  ');
      await service.stop();

      expect(
        recordedCalls.map((call) => call.method).toList(),
        <String>['checkAvailability', 'speak', 'stop'],
      );
      expect(
        recordedCalls[1].arguments,
        <String, Object>{'text': 'apple'},
      );
    });

    test('공백 문자열은 네이티브 speak를 호출하지 않는다', () async {
      final recordedCalls = <MethodCall>[];
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(testChannel, (methodCall) async {
            recordedCalls.add(methodCall);
            return true;
          });

      final service = MethodChannelTtsService(channel: testChannel);
      await service.speak('   ');

      expect(recordedCalls, isEmpty);
    });

    test('채널 미구현(MissingPluginException) 시 예외 없이 false를 반환하고 speak·stop을 건너뛴다', () async {
      final service = MethodChannelTtsService(channel: testChannel);

      expect(await service.checkAvailability(), isFalse);
      await service.speak('hello');
      await service.stop();
    });
  });
}
