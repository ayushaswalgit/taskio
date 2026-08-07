import 'dart:async';
import 'dart:io';
import 'package:connectivity_plus/connectivity_plus.dart';

/// Production-ready network service using connectivity_plus as the primary connectivity source.
class NetworkInfoService {
  final Connectivity _connectivity;
  final StreamController<bool> _controller = StreamController<bool>.broadcast();
  StreamSubscription<List<ConnectivityResult>>? _subscription;
  bool _lastStatus = false;
  bool _isChecking = false;

  NetworkInfoService({Connectivity? connectivity})
      : _connectivity = connectivity ?? Connectivity() {
    _initMonitoring();
  }

  /// Emits `true` when internet connectivity is restored/available, `false` when offline.
  Stream<bool> get onConnectivityChanged => _controller.stream;

  /// Returns current cached connection status.
  bool get isConnected => _lastStatus;

  void _initMonitoring() {
    // Perform initial check
    checkConnectivity();

    // Listen to native OS connectivity changes as primary source
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      _processConnectivityResults(results);
    });
  }

  /// Explicitly checks connectivity status using connectivity_plus, with optional secondary reachability verification.
  Future<bool> checkConnectivity() async {
    if (_isChecking) return _lastStatus;
    _isChecking = true;

    try {
      final results = await _connectivity.checkConnectivity();
      return await _processConnectivityResults(results);
    } catch (_) {
      return _lastStatus;
    } finally {
      _isChecking = false;
    }
  }

  Future<bool> _processConnectivityResults(List<ConnectivityResult> results) async {
    final hasNetworkInterface = results.isNotEmpty &&
        results.any((result) => result != ConnectivityResult.none);

    bool hasInternet = false;

    if (hasNetworkInterface) {
      // Secondary fallback check to confirm active internet access (e.g. avoid captive portals)
      hasInternet = await _verifyInternetAccess();
    }

    if (hasInternet != _lastStatus) {
      _lastStatus = hasInternet;
      _controller.add(hasInternet);
    }

    return hasInternet;
  }

  /// Secondary fallback check to verify true internet reachability.
  Future<bool> _verifyInternetAccess() async {
    try {
      final result = await InternetAddress.lookup('dns.google').timeout(
        const Duration(seconds: 3),
        onTimeout: () => <InternetAddress>[],
      );
      return result.isNotEmpty && result[0].rawAddress.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  void dispose() {
    _subscription?.cancel();
    _controller.close();
  }
}
