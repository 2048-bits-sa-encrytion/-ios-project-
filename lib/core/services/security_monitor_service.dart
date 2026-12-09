import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:device_info_plus/device_info_plus.dart';

import '../../core/models/osint_models.dart';
import '../services/network_service.dart';
import '../services/storage_service.dart';

/// On-device network security monitor.
///
/// iOS heavily restricts low-level network access (ARP tables, MAC addresses,
/// SSID) without special entitlements that a free Apple ID cannot obtain.
/// This service implements only what iOS permits, runs checks while the app
/// is open, and is honest about its limitations in the UI.
class SecurityMonitorService {
  static final SecurityMonitorService _instance = SecurityMonitorService._internal();
  factory SecurityMonitorService() => _instance;
  SecurityMonitorService._internal();

  final OsintNetworkService _network = OsintNetworkService();
  final StorageService _storage = StorageService();
  final Connectivity _connectivity = Connectivity();
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Timer? _monitorTimer;
  bool _monitoring = false;

  // Last known gateway reachability state
  bool? _lastGatewayReachable;
  // Last known DNS resolution state
  bool? _lastDnsOk;
  // Last known connectivity type
  List<ConnectivityResult>? _lastConnectivity;

  /// Start periodic security checks. Runs only while the app is open.
  void startMonitoring() {
    if (_monitoring) return;
    _monitoring = true;
    _monitorTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _runChecks();
    });
    // Run immediately once
    _runChecks();
  }

  /// Stop monitoring. Call when the app goes to the background or the
  // security screen is closed.
  void stopMonitoring() {
    _monitoring = false;
    _monitorTimer?.cancel();
    _monitorTimer = null;
  }

  Future<void> _runChecks() async {
    try {
      await _checkGatewayReachability();
      await _checkDnsResolution();
      await _checkConnectivityChange();
    } catch (_) {
      // Never throw from the monitor loop
    }
  }

  /// Check whether the gateway/DNS is reachable by contacting a reliable host.
  Future<void> _checkGatewayReachability() async {
    // Use a lightweight GET to a stable public endpoint as a reachability proxy.
    final result = await _network.get(
      'https://dns.google/resolve?name=example.com&type=A',
      timeout: const Duration(seconds: 8),
    );

    final reachable = result.success && !result.isNotFound;
    final previous = _lastGatewayReachable;
    _lastGatewayReachable = reachable;

    if (previous != null && previous != reachable && !reachable) {
      await _storage.addSecurityEvent(SecurityEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        type: SecurityEventType.gatewayReachability,
        title: 'Gateway became unreachable',
        description:
            'The network gateway or DNS resolver stopped responding. '
            'This may indicate a network issue or interference.',
        details: {
          'ip': 'dns.google',
          'reachable': 'false',
          'checkedAt': DateTime.now().toIso8601String(),
        },
      ));
    }
  }

  /// Check DNS resolution for known hosts.
  Future<void> _checkDnsResolution() async {
    final result = await _network.get(
      'https://dns.google/resolve?name=example.com&type=A',
      timeout: const Duration(seconds: 8),
    );

    final ok = result.success && !result.isNotFound;
    final previous = _lastDnsOk;
    _lastDnsOk = ok;

    if (previous != null && previous != ok && !ok) {
      await _storage.addSecurityEvent(SecurityEvent(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        timestamp: DateTime.now(),
        type: SecurityEventType.dnsChange,
        title: 'DNS resolution degraded',
        description:
            'DNS resolution for a known host failed. This may indicate '
            'DNS manipulation or a network issue.',
        details: {
          'host': 'example.com',
          'ok': 'false',
          'checkedAt': DateTime.now().toIso8601String(),
        },
      ));
    }
  }

  /// Detect Wi-Fi / connectivity type changes.
  Future<void> _checkConnectivityChange() async {
    try {
      final result = await _connectivity.checkConnectivity();
      final current = result;
      final previous = _lastConnectivity;
      _lastConnectivity = current;

      final currentHasConnection =
          !current.contains(ConnectivityResult.none);
      final previousHasConnection = previous == null
          ? false
          : !previous.contains(ConnectivityResult.none);

      if (previousHasConnection != currentHasConnection) {
        await _storage.addSecurityEvent(SecurityEvent(
          id: DateTime.now().millisecondsSinceEpoch.toString(),
          timestamp: DateTime.now(),
          type: SecurityEventType.wifiChange,
          title: 'Network connection changed',
          description:
              currentHasConnection
                  ? 'Connection restored.'
                  : 'Connection lost.',
          details: {
            'from': previous?.map((e) => e.name).toList().toString() ?? 'unknown',
            'to': current.map((e) => e.name).toList().toString(),
            'connected': currentHasConnection.toString(),
            'checkedAt': DateTime.now().toIso8601String(),
          },
        ));
      }
    } catch (_) {
      // Connectivity checks may not be available; ignore silently
    }
  }

  /// Perform an on-demand TLS certificate sanity check for a host.
  /// Returns true if the host is reachable over HTTPS.
  Future<bool> tlsSanityCheck(String host) async {
    try {
      final result = await _network.get(
        'https://$host',
        timeout: const Duration(seconds: 10),
      );
      return result.success;
    } catch (_) {
      return false;
    }
  }

  /// Get device information (non-personal) for the security screen.
  Future<Map<String, String>> getDeviceInfo() async {
    final info = <String, String>{};
    try {
      final androidInfo = await _deviceInfo.androidInfo;
      info['model'] = androidInfo.model;
      info['version'] = androidInfo.version.release;
    } catch (_) {
      try {
        final iosInfo = await _deviceInfo.iosInfo;
        info['model'] = iosInfo.utsname.machine;
        info['version'] = iosInfo.systemVersion;
      } catch (_) {
        info['model'] = 'Unknown';
        info['version'] = 'Unknown';
      }
    }
    return info;
  }

  /// Manual ARP spoof status check. On iOS, direct ARP table access is not
  /// available without jailbreak/private entitlements. We report based on
  /// observable network signals and are honest about the limitation.
  Future<Map<String, dynamic>> arpSpoofStatus() async {
    final gatewayReachable = _lastGatewayReachable ?? false;
    final dnsOk = _lastDnsOk ?? false;

    return {
      'monitoring': _monitoring,
      'gatewayReachable': gatewayReachable,
      'dnsOk': dnsOk,
      'note':
          'iOS restricts direct ARP table access. This monitor uses '
          'reachability and DNS signals while the app is open. '
          'It cannot read raw ARP tables on a non-jailbroken device.',
    };
  }

  void dispose() {
    stopMonitoring();
  }
}
