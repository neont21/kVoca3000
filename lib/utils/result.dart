/// 비동기 작업 및 비즈니스 로직의 성공([Ok]) 또는 실패([Error])를 명시적으로 표현하는
/// 봉인(sealed) 결과 타입입니다.
///
/// 모든 Repository와 UseCase 계층은 예외를 호출부로 전파하는 대신 [Result]를 반환합니다.
/// 호출부에서는 반드시 `switch` 문 또는 표현식을 사용하여 [Ok]와 [Error] 분기를
/// 전수 처리해야 합니다.
sealed class Result<T> {
  /// 불변 기반 생성자.
  const Result();

  /// 성공 결과 [Ok]를 생성합니다.
  const factory Result.ok(T value) = Ok<T>;

  /// 실패 결과 [Error]를 생성합니다.
  const factory Result.error(
    Exception error, [
    StackTrace? stackTrace,
  ]) = Error<T>;
}

/// 작업 성공 시 도메인 결과 값 [value]를 보관하는 불변 클래스입니다.
final class Ok<T> extends Result<T> {
  /// 성공 결과 값 [value]로 [Ok] 인스턴스를 생성합니다.
  const Ok(this.value);

  /// 성공 시 반환된 불변 도메인 값.
  final T value;

  @override
  String toString() => 'Result<$T>.ok($value)';
}

/// 작업 실패 시 원인 예외 [error]와 선택적 [stackTrace]를 보관하는 불변 클래스입니다.
final class Error<T> extends Result<T> {
  /// 실패 원인 [error]와 선택적 [stackTrace]로 [Error] 인스턴스를 생성합니다.
  const Error(this.error, [this.stackTrace]);

  /// 실패 원인을 나타내는 예외 객체.
  final Exception error;

  /// 진단 및 로깅을 위한 스택 트레이스.
  final StackTrace? stackTrace;

  @override
  String toString() => 'Result<$T>.error($error)';
}
