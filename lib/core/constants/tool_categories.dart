import 'package:flutter/material.dart';

import 'app_constants.dart';
import '../models/osint_models.dart';

/// All OSINT categories, in display order. Each has a calm neutral color
/// (muted indigo/slate family) — no chaotic hacker palette.
final List<OsintCategory> osintCategories = const [
  OsintCategory(
    id: 'website_domain',
    name: 'Website / Domain',
    description: 'WHOIS, DNS, TLS, headers, tech fingerprinting, archives',
    icon: Icons.public,
    color: Color(0xFF5B6BC7),
  ),
  OsintCategory(
    id: 'ip',
    name: 'IP Address',
    description: 'Geolocation, ASN, reverse DNS, reputation, ports',
    icon: Icons.wifi_tethering,
    color: Color(0xFF6B7CC8),
  ),
  OsintCategory(
    id: 'geo_location',
    name: 'Geo / Location',
    description: 'Coordinates, places, timezones, reverse geocode',
    icon: Icons.location_on,
    color: Color(0xFF7C8CD4),
  ),
  OsintCategory(
    id: 'username',
    name: 'Username',
    description: 'Check a username across public platforms',
    icon: Icons.person_outline,
    color: Color(0xFF8C9DE0),
  ),
  OsintCategory(
    id: 'email',
    name: 'Email',
    description: 'Breach check, format validation, disposable domains, MX',
    icon: Icons.email_outlined,
    color: Color(0xFF9CADDC),
  ),
  OsintCategory(
    id: 'phone',
    name: 'Phone',
    description: 'Carrier, region, type estimation from public sources',
    icon: Icons.phone_outlined,
    color: Color(0xFFACBDE8),
  ),
  OsintCategory(
    id: 'social_profile',
    name: 'Social / Profile',
    description: 'Free public profile lookups and endpoints',
    icon: Icons.people_outline,
    color: Color(0xFFBCCDF4),
  ),
  OsintCategory(
    id: 'hash_file',
    name: 'Hash / File',
    description: 'Hash identification, lookup, file-type detection',
    icon: Icons.lock_outline,
    color: Color(0xFFCCDDFF),
  ),
  OsintCategory(
    id: 'network_dns',
    name: 'Network / DNS',
    description: 'DNS records, zone info, passive DNS, certificate transparency',
    icon: Icons.dns_outlined,
    color: Color(0xFFDCE8FF),
  ),
  OsintCategory(
    id: 'security_threat',
    name: 'Security / Threat',
    description: 'Free reputation lookups, malware hash checks',
    icon: Icons.shield_outlined,
    color: Color(0xFFE7EEFF),
  ),
  OsintCategory(
    id: 'utility',
    name: 'Utility / Misc',
    description: 'URL expansion, encoding, timestamps, text, image metadata, QR',
    icon: Icons.build,
    color: Color(0xFFF0F3FF),
  ),
  OsintCategory(
    id: 'security_monitor',
    name: 'Security Monitor',
    description: 'On-device network security checks and event log',
    icon: Icons.security_outlined,
    color: AppColors.brand,
  ),
];

/// Find a category by id.
OsintCategory? categoryById(String id) {
  return osintCategories.firstWhere(
    (c) => c.id == id,
    orElse: () => osintCategories.first,
  );
}

/// Category display order used for the home screen grid.
final List<String> categoryDisplayOrder = [
  'website_domain',
  'ip',
  'geo_location',
  'username',
  'email',
  'phone',
  'social_profile',
  'hash_file',
  'network_dns',
  'security_threat',
  'utility',
  'security_monitor',
];
