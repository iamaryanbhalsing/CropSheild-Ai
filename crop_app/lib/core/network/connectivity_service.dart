import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

enum ConnectivityStatus { online, offline }

class ConnectivityService {
  final Connectivity _connectivity = Connectivity();
  ConnectivityStatus _currentStatus = ConnectivityStatus.offline;

  bool get isConnected => _currentStatus == ConnectivityStatus.online;

  Stream<ConnectivityStatus> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map((result) {
      final hasConnection = result == ConnectivityResult.wifi ||
          result == ConnectivityResult.mobile ||
          result == ConnectivityResult.ethernet;
      return hasConnection ? ConnectivityStatus.online : ConnectivityStatus.offline;
    });
  }

  Future<ConnectivityStatus> checkConnectivity() async {
    final result = await _connectivity.checkConnectivity();
    final hasConnection = result == ConnectivityResult.wifi ||
        result == ConnectivityResult.mobile ||
        result == ConnectivityResult.ethernet;
    _currentStatus = hasConnection ? ConnectivityStatus.online : ConnectivityStatus.offline;
    return _currentStatus;
  }
}

final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});

final connectivityStatusProvider = StreamProvider<ConnectivityStatus>((ref) {
  final service = ref.watch(connectivityServiceProvider);
  return service.onConnectivityChanged;
});

final isOnlineProvider = Provider<bool>((ref) {
  final connectivity = ref.watch(connectivityStatusProvider);
  return connectivity.when(
    data: (status) => status == ConnectivityStatus.online,
    loading: () => false,
    error: (_, __) => false,
  );
});
