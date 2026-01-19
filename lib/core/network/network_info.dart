import 'package:connectivity_plus/connectivity_plus.dart';

/// Abstract interface for network connectivity check
abstract class NetworkInfo {
  Future<bool> get isConnected;
  Stream<bool> get onConnectivityChanged;
}

/// Implementation of NetworkInfo using connectivity_plus
class NetworkInfoImpl implements NetworkInfo {
  final Connectivity _connectivity;

  NetworkInfoImpl({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity();

  @override
  Future<bool> get isConnected async {
    final result = await _connectivity.checkConnectivity();
    return _isConnectedFromResult(result);
  }

  @override
  Stream<bool> get onConnectivityChanged {
    return _connectivity.onConnectivityChanged.map(_isConnectedFromResult);
  }

  bool _isConnectedFromResult(List<ConnectivityResult> result) {
    // Connected if any network is available (not none)
    return result.isNotEmpty && !result.contains(ConnectivityResult.none);
  }
}
