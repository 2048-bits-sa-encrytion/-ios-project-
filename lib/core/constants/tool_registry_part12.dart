import 'package:flutter/material.dart';

import '../models/osint_models.dart';
import 'osint_icons.dart';

OsintTool _api0(String id, String name, String desc, String cat,
    IconData icon, String endpoint, {String summary = '', String? disclaimer}) {
  return OsintTool(
    id: id,
    name: name,
    description: desc,
    category: cat,
    icon: icon,
    type: OsintToolType.api,
    endpoint: endpoint,
    parameters: const [],
    resultSummary: summary,
    isOnDevice: false,
    disclaimer: disclaimer,
  );
}

OsintTool _device0(String id, String name, String desc, String cat,
    IconData icon, {String summary = '', String? disclaimer}) {
  return OsintTool(
    id: id,
    name: name,
    description: desc,
    category: cat,
    icon: icon,
    type: OsintToolType.onDevice,
    endpoint: null,
    parameters: const [],
    resultSummary: summary,
    isOnDevice: true,
    disclaimer: disclaimer,
  );
}

// ════════════════════════════════════════════════════════════════════════════
// CATEGORY: Security Monitor
// ════════════════════════════════════════════════════════════════════════════

final List<OsintTool> securityMonitorTools = [
  _device0(
    'sec_arp_status',
    'ARP Spoof Status',
    'Current ARP spoofing detection status (on-device).',
    'security_monitor',
    OsintIcons.security,
    summary: 'Monitoring',
    disclaimer:
        'iOS restricts direct ARP table access without special entitlements. '
        'This check uses available network reachability signals while the app is open.',
  ),
  _device0(
    'sec_gateway_mac',
    'Gateway MAC Check',
    'Check the current gateway MAC address (on-device, while app is open).',
    'security_monitor',
    OsintIcons.network,
    summary: 'Gateway MAC',
    disclaimer:
        'Direct MAC address access is restricted on iOS. This reports reachability-based signals.',
  ),
  _device0(
    'sec_duplicate_mac',
    'Duplicate MAC Detection',
    'Detect duplicate MACs claiming different IPs (on-device, while app is open).',
    'security_monitor',
    OsintIcons.shield,
    summary: 'Duplicate MAC scan',
    disclaimer:
        'Limited by iOS network access restrictions; reports what is observable.',
  ),
  _device0(
    'sec_wifi_change',
    'Wi-Fi Network Change',
    'Detect when the connected Wi-Fi network changes (while app is open).',
    'security_monitor',
    OsintIcons.location,
    summary: 'Network change',
    disclaimer:
        'iOS restricts SSID access without the Access WiFi Information entitlement.',
  ),
  _device0(
    'sec_gateway_reachability',
    'Gateway Reachability',
    'Check whether the network gateway is reachable.',
    'security_monitor',
    OsintIcons.ping,
    summary: 'Reachable',
  ),
  _device0(
    'sec_dns_resolution',
    'DNS Resolution Check',
    'Check whether DNS resolution is working for known hosts.',
    'security_monitor',
    OsintIcons.dns,
    summary: 'DNS status',
  ),
  _device0(
    'sec_tls_cert_check',
    'TLS Certificate Check',
    'Check TLS certificate validity for visited hosts.',
    'security_monitor',
    OsintIcons.certificate,
    summary: 'TLS status',
    disclaimer:
        'Checks certificate validity for hosts the app contacts; not a full TLS inspector.',
  ),
  _device0(
    'sec_event_log',
    'Security Event Log',
    'View the persistent log of on-device security events.',
    'security_monitor',
    OsintIcons.history,
    summary: 'Event log',
  ),
  _device0(
    'sec_network_interfaces',
    'Network Interfaces',
    'List available network interfaces on the device.',
    'security_monitor',
    OsintIcons.network,
    summary: 'Interfaces',
  ),
  _device0(
    'sec_device_info',
    'Device Info',
    'Device model, OS version, and identifier (non-personal).',
    'security_monitor',
    OsintIcons.security,
    summary: 'Device info',
  ),
];
