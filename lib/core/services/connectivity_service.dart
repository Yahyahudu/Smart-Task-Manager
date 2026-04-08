import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Stream provider for connectivity status
final connectivityProvider = StreamProvider<bool>((ref) {
  return Connectivity().onConnectivityChanged.map(
    (List<ConnectivityResult> results) {
      return results.isNotEmpty &&
          !results.contains(ConnectivityResult.none);
    },
  );
});

/// Simple service to check connectivity on demand
class ConnectivityService {
  final Connectivity _connectivity = Connectivity();

  Future<bool> isConnected() async {
    final List<ConnectivityResult> results =
        await _connectivity.checkConnectivity();

    return results.isNotEmpty &&
        !results.contains(ConnectivityResult.none);
  }
}

/// Provider for the service
final connectivityServiceProvider = Provider<ConnectivityService>((ref) {
  return ConnectivityService();
});