import 'package:flutter/foundation.dart';

/// 애플리케이션 전 계층에서 사용하는 도메인 예외의 최상위 봉인(sealed) 타입입니다.
///
/// Service 계층은 플랫폼·라이브러리 원시 예외(`FlutterError`, `FormatException`,
/// `SqliteException` 등)를 경계에서 즉시 [AppException] 하위 타입으로 변환합니다.
@immutable
sealed class AppException implements Exception {
  /// 사용자 안내 메시지 [userMessage]와 진단용 원인 [cause]로 생성합니다.
  const AppException({required this.userMessage, this.cause});

  /// UI에 안전하게 노출할 수 있는 한국어 안내 메시지.
  final String userMessage;

  /// 로깅 및 디버깅용 원본 예외 객체.
  final Object? cause;

  @override
  String toString() => '$runtimeType: $userMessage (cause: $cause)';
}

/// 앱 내장 정적 어휘·구문 번들 에셋이 존재하지 않을 때 발생하는 예외입니다.
final class AssetBundleNotFoundException extends AppException {
  /// 누락된 에셋 경로 [assetPath]로 생성합니다.
  const AssetBundleNotFoundException({
    required this.assetPath,
    super.cause,
  }) : super(userMessage: '학습 데이터 번들을 찾을 수 없습니다.');

  /// 누락된 에셋 경로.
  final String assetPath;
}

/// 정적 번들 JSON이 손상되었거나 스키마 역직렬화에 실패했을 때 발생하는 예외입니다.
final class AssetBundleCorruptedException extends AppException {
  /// 손상된 에셋 경로 [assetPath]로 생성합니다.
  const AssetBundleCorruptedException({
    required this.assetPath,
    super.cause,
  }) : super(userMessage: '학습 데이터 파일이 손상되어 불러올 수 없습니다.');

  /// 손상된 에셋 경로.
  final String assetPath;
}

/// 로컬 데이터베이스(SQLite/Drift) 읽기·쓰기 작업 실패 시 발생하는 예외입니다.
final class LocalDatabaseException extends AppException {
  /// 실패한 작업 설명 [operation]으로 생성합니다.
  const LocalDatabaseException({
    required this.operation,
    super.cause,
  }) : super(userMessage: '로컬 학습 데이터를 처리하는 중 오류가 발생했습니다.');

  /// 실패한 DB 작업 이름 (진단용).
  final String operation;
}

/// 원격 인증·동기화·번들 다운로드 서비스 호출 실패 시 발생하는 예외입니다.
final class RemoteServiceException extends AppException {
  /// [RemoteServiceException] 인스턴스를 생성합니다.
  const RemoteServiceException({
    super.userMessage = '서버와 통신하는 중 오류가 발생했습니다.',
    super.cause,
  });
}
