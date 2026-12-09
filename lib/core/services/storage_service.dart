import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/osint_models.dart';

/// Local storage for settings, cache, history, favorites, and security log.
///
/// Data is stored as JSON files in the app's documents directory, plus
/// SharedPreferences for simple settings. No database migrations needed.
class StorageService {
  static final StorageService _instance = StorageService._internal();
  factory StorageService() => _instance;
  StorageService._internal();

  SharedPreferences? _prefs;
  Directory? _docDir;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _docDir = await getApplicationDocumentsDirectory();
  }

  // ════════════════════════════════════════════════════════════════════
  // Settings
  // ════════════════════════════════════════════════════════════════════

  static const String _keyTheme = 'theme_mode'; // 'system', 'light', 'dark'
  static const String _keyExportFormat = 'default_export_format';
  static const String _keyCacheEnabled = 'cache_enabled';

  ThemeMode get themeMode {
    final raw = _prefs?.getString(_keyTheme) ?? 'system';
    switch (raw) {
      case 'light':
        return ThemeMode.light;
      case 'dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    final raw = switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    };
    await _prefs?.setString(_keyTheme, raw);
  }

  ExportFormat get defaultExportFormat {
    final raw = _prefs?.getString(_keyExportFormat) ?? 'text';
    switch (raw) {
      case 'json':
        return ExportFormat.json;
      case 'pdf':
        return ExportFormat.pdf;
      default:
        return ExportFormat.text;
    }
  }

  Future<void> setDefaultExportFormat(ExportFormat format) async {
    final raw = switch (format) {
      ExportFormat.text => 'text',
      ExportFormat.json => 'json',
      ExportFormat.pdf => 'pdf',
    };
    await _prefs?.setString(_keyExportFormat, raw);
  }

  bool get cacheEnabled => _prefs?.getBool(_keyCacheEnabled) ?? true;

  Future<void> setCacheEnabled(bool enabled) async {
    await _prefs?.setBool(_keyCacheEnabled, enabled);
  }

  // ════════════════════════════════════════════════════════════════════
  // Cache (tool results)
  // ════════════════════════════════════════════════════════════════════

  static const int _cacheMaxAgeHours = 24;
  static const String _cacheDirName = 'cache';

  Future<String?> getCachedResult(String toolId, String inputHash) async {
    if (!cacheEnabled) return null;
    final file = File('${_docDir?.path}/$_cacheDirName/${toolId}_$inputHash.json');
    if (!await file.exists()) return null;
    final content = await file.readAsString();
    try {
      final data = jsonDecode(content) as Map<String, dynamic>;
      final cachedAt = DateTime.parse(data['cachedAt'] as String);
      if (DateTime.now().difference(cachedAt).inHours > _cacheMaxAgeHours) {
        await file.delete();
        return null;
      }
      return data['result'] as String;
    } catch (_) {
      return null;
    }
  }

  Future<void> cacheResult(String toolId, String inputHash, String result) async {
    if (!cacheEnabled) return;
    final dir = Directory('${_docDir?.path}/$_cacheDirName');
    if (!await dir.exists()) await dir.create(recursive: true);
    final file = File('${dir.path}/${toolId}_$inputHash.json');
    await file.writeAsString(jsonEncode({
      'result': result,
      'cachedAt': DateTime.now().toIso8601String(),
    }));
  }

  Future<void> clearCache() async {
    final dir = Directory('${_docDir?.path}/$_cacheDirName');
    if (await dir.exists()) {
      await dir.delete(recursive: true);
    }
  }

  // ════════════════════════════════════════════════════════════════════
  // History
  // ════════════════════════════════════════════════════════════════════

  static const String _historyFile = 'history.json';

  List<Map<String, dynamic>> get history {
    final file = File('${_docDir?.path}/$_historyFile');
    if (!file.existsSync()) return [];
    try {
      final data = jsonDecode(file.readAsStringSync()) as List;
      return data.cast<Map<String, dynamic>>();
    } catch (_) {
      return [];
    }
  }

  Future<void> addToHistory({
    required String toolId,
    required String toolName,
    required String category,
    required String input,
    required OsintResult result,
  }) async {
    final file = File('${_docDir?.path}/$_historyFile');
    final current = history;
    current.insert(0, {
      'toolId': toolId,
      'toolName': toolName,
      'category': category,
      'input': input,
      'executedAt': result.executedAt.toIso8601String(),
      'status': result.status.toString(),
      'summary': result.summary ?? '',
      'errorMessage': result.errorMessage ?? '',
    });
    // Keep last 500 entries
    if (current.length > 500) current.removeRange(500, current.length);
    await file.writeAsString(jsonEncode(current));
  }

  Future<void> clearHistory() async {
    final file = File('${_docDir?.path}/$_historyFile');
    if (await file.exists()) await file.delete();
  }

  // ════════════════════════════════════════════════════════════════════
  // Favorites
  // ════════════════════════════════════════════════════════════════════

  static const String _favoritesFile = 'favorites.json';

  List<String> get favorites {
    final file = File('${_docDir?.path}/$_favoritesFile');
    if (!file.existsSync()) return [];
    try {
      final data = jsonDecode(file.readAsStringSync()) as List;
      return data.cast<String>();
    } catch (_) {
      return [];
    }
  }

  Future<void> toggleFavorite(String toolId) async {
    final file = File('${_docDir?.path}/$_favoritesFile');
    final current = favorites;
    if (current.contains(toolId)) {
      current.remove(toolId);
    } else {
      current.add(toolId);
    }
    await file.writeAsString(jsonEncode(current));
  }

  bool isFavorite(String toolId) => favorites.contains(toolId);

  // ════════════════════════════════════════════════════════════════════
  // Security Event Log
  // ════════════════════════════════════════════════════════════════════

  static const String _securityLogFile = 'security_log.json';

  List<SecurityEvent> get securityEvents {
    final file = File('${_docDir?.path}/$_securityLogFile');
    if (!file.existsSync()) return [];
    try {
      final data = jsonDecode(file.readAsStringSync()) as List;
      return data
          .map((e) => SecurityEvent(
                id: e['id'] as String,
                timestamp: DateTime.parse(e['timestamp'] as String),
                type: SecurityEventType.values.firstWhere(
                  (t) => t.toString() == e['type'],
                  orElse: () => SecurityEventType.generic,
                ),
                title: e['title'] as String,
                description: e['description'] as String,
                details: Map<String, String>.from(
                  (e['details'] as Map?)?.cast<String, String>() ?? {},
                ),
                resolved: e['resolved'] as bool? ?? false,
              ))
          .toList()
        ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    } catch (_) {
      return [];
    }
  }

  Future<void> addSecurityEvent(SecurityEvent event) async {
    final file = File('${_docDir?.path}/$_securityLogFile');
    final current = securityEvents;
    current.insert(0, event);
    if (current.length > 1000) current.removeRange(1000, current.length);
    await file.writeAsString(jsonEncode(
      current.map((e) => {
        'id': e.id,
        'timestamp': e.timestamp.toIso8601String(),
        'type': e.type.toString(),
        'title': e.title,
        'description': e.description,
        'details': e.details,
        'resolved': e.resolved,
      }).toList(),
    ));
  }

  Future<void> clearSecurityLog() async {
    final file = File('${_docDir?.path}/$_securityLogFile');
    if (await file.exists()) await file.delete();
  }

  Future<void> markEventResolved(String eventId) async {
    final file = File('${_docDir?.path}/$_securityLogFile');
    final current = securityEvents;
    final index = current.indexWhere((e) => e.id == eventId);
    if (index != -1) {
      current[index] = current[index].copyWith(resolved: true);
      await file.writeAsString(jsonEncode(
        current.map((e) => {
          'id': e.id,
          'timestamp': e.timestamp.toIso8601String(),
          'type': e.type.toString(),
          'title': e.title,
          'description': e.description,
          'details': e.details,
          'resolved': e.resolved,
        }).toList(),
      ));
    }
  }
}

/// Simple hash for cache keys.
String hashInput(String input) {
  var hash = 0;
  for (var i = 0; i < input.length; i++) {
    hash = ((hash << 5) - hash) + input.codeUnitAt(i);
    hash = hash & hash; // Convert to 32bit integer
  }
  return hash.abs().toString();
}
