import 'package:flutter_test/flutter_test.dart';
import 'package:k_voca_3000/utils/result.dart';

void main() {
  group('Result<T> sealed class', () {
    test('Ok 결과를 switch 문으로 안전하게 분해한다', () {
      const Result<int> result = Result.ok(3000);

      final extracted = switch (result) {
        Ok(:final value) => value,
        Error() => -1,
      };

      expect(extracted, 3000);
    });

    test('Error 결과의 예외와 스택 트레이스를 switch 문으로 안전하게 처리한다', () {
      final exception = FormatException('잘못된 번들 포맷');
      final stackTrace = StackTrace.current;
      final Result<int> result = Result.error(exception, stackTrace);

      final message = switch (result) {
        Ok(:final value) => 'ok:$value',
        Error(:final error, stackTrace: final capturedTrace) =>
          capturedTrace != null ? error.toString() : 'no-trace',
      };

      expect(message, contains('잘못된 번들 포맷'));
    });
  });
}
