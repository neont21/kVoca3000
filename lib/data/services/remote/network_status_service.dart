import 'package:connectivity_plus/connectivity_plus.dart';

/// 기기의 실시간 네트워크 연결 가능 여부를 관찰하는 추상 서비스 인터페이스입니다.
abstract interface class NetworkStatusService {
  /// 현재 기기가 네트워크에 연결되어 있는지 일회성으로 조회합니다.
  Future<bool> checkIsOnline();

  /// 기기의 네트워크 연결 상태(`true`: 온라인, `false`: 오프라인)를
  /// 초기값 포함 실시간 스트림으로 방출합니다.
  Stream<bool> watchIsOnline();
}

/// `connectivity_plus`를 사용해 iOS·Android·Web의 실시간 네트워크 연결 상태를
/// 감지하는 [NetworkStatusService] 구현체입니다.
final class ConnectivityNetworkStatusService implements NetworkStatusService {
  /// [connectivity] 인스턴스를 주입받아 생성합니다.
  ConnectivityNetworkStatusService({Connectivity? connectivity})
    : _connectivity = connectivity ?? Connectivity();

  final Connectivity _connectivity;

  @override
  Future<bool> checkIsOnline() async {
    final results = await _connectivity.checkConnectivity();
    return _hasActiveNetwork(results);
  }

  @override
  Stream<bool> watchIsOnline() {
    return _watchRaw().distinct();
  }

  Stream<bool> _watchRaw() async* {
    yield await checkIsOnline();
    await for (final results in _connectivity.onConnectivityChanged) {
      yield _hasActiveNetwork(results);
    }
  }

  static bool _hasActiveNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }
}

/// 단위·위젯 테스트 환경에서 플랫폼 채널 없이 항상 온라인 상태를 반환하는
/// [NetworkStatusService] 구현체입니다.
final class AlwaysOnlineNetworkStatusService implements NetworkStatusService {
  /// [AlwaysOnlineNetworkStatusService] 인스턴스를 생성합니다.
  const AlwaysOnlineNetworkStatusService();

  @override
  Future<bool> checkIsOnline() async => true;

  @override
  Stream<bool> watchIsOnline() => Stream<bool>.value(true);
}
