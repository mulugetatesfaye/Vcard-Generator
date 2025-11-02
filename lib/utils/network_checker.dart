import 'package:connectivity_plus/connectivity_plus.dart';

/// Utility class to check network connectivity
class NetworkChecker {
  static final NetworkChecker _instance = NetworkChecker._internal();
  factory NetworkChecker() => _instance;
  NetworkChecker._internal();

  final Connectivity _connectivity = Connectivity();

  /// Check if device is connected to internet
  Future<bool> isConnected() async {
    try {
      final connectivityResult = await _connectivity.checkConnectivity();
      // Check if any of the connectivity results is not 'none'
      return !connectivityResult.contains(ConnectivityResult.none) &&
          connectivityResult.isNotEmpty;
    } catch (e) {
      return false;
    }
  }

  /// Get connectivity status stream
  Stream<List<ConnectivityResult>> get onConnectivityChanged =>
      _connectivity.onConnectivityChanged;

  /// Get current connectivity status
  Future<List<ConnectivityResult>> getCurrentStatus() async {
    try {
      return await _connectivity.checkConnectivity();
    } catch (e) {
      return [ConnectivityResult.none];
    }
  }

  /// Check if connected via WiFi
  Future<bool> isConnectedViaWiFi() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.contains(ConnectivityResult.wifi);
    } catch (e) {
      return false;
    }
  }

  /// Check if connected via mobile data
  Future<bool> isConnectedViaMobile() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.contains(ConnectivityResult.mobile);
    } catch (e) {
      return false;
    }
  }

  /// Check if connected via ethernet
  Future<bool> isConnectedViaEthernet() async {
    try {
      final results = await _connectivity.checkConnectivity();
      return results.contains(ConnectivityResult.ethernet);
    } catch (e) {
      return false;
    }
  }

  /// Get a human-readable connectivity status string
  Future<String> getConnectivityStatus() async {
    try {
      final results = await _connectivity.checkConnectivity();

      if (results.isEmpty || results.contains(ConnectivityResult.none)) {
        return 'No Connection';
      }

      final List<String> connections = [];

      if (results.contains(ConnectivityResult.wifi)) {
        connections.add('WiFi');
      }
      if (results.contains(ConnectivityResult.mobile)) {
        connections.add('Mobile Data');
      }
      if (results.contains(ConnectivityResult.ethernet)) {
        connections.add('Ethernet');
      }
      if (results.contains(ConnectivityResult.vpn)) {
        connections.add('VPN');
      }
      if (results.contains(ConnectivityResult.bluetooth)) {
        connections.add('Bluetooth');
      }

      return connections.isEmpty ? 'Unknown' : connections.join(', ');
    } catch (e) {
      return 'Error checking connectivity';
    }
  }
}
