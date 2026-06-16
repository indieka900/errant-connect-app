import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final networkInfoProvider = Provider<NetworkInfo>((ref) {
  return NetworkInfo(Connectivity());
});

class NetworkInfo {
  NetworkInfo(this._connectivity);

  final Connectivity _connectivity;

  Stream<bool> get onStatusChange async* {
    yield await isConnected;
    await for (final results in _connectivity.onConnectivityChanged) {
      yield _isConnected(results);
    }
  }

  Future<bool> get isConnected async {
    final results = await _connectivity.checkConnectivity();
    return _isConnected(results);
  }

  bool _isConnected(List<ConnectivityResult> results) {
    return results.any((r) => r != ConnectivityResult.none);
  }
}
