import 'package:flutter/material.dart';

import '../models/osint_models.dart';
import '../../core/services/storage_service.dart';

/// Central app state: theme, export format, cache, and refresh triggers.
class AppProvider extends ChangeNotifier {
  final StorageService _storage;

  AppProvider(this._storage);

  ThemeMode get themeMode => _storage.themeMode;
  ExportFormat get defaultExportFormat => _storage.defaultExportFormat;
  bool get cacheEnabled => _storage.cacheEnabled;

  Future<void> setThemeMode(ThemeMode mode) async {
    await _storage.setThemeMode(mode);
    notifyListeners();
  }

  Future<void> setDefaultExportFormat(ExportFormat format) async {
    await _storage.setDefaultExportFormat(format);
    notifyListeners();
  }

  Future<void> setCacheEnabled(bool enabled) async {
    await _storage.setCacheEnabled(enabled);
    notifyListeners();
  }

  /// Call to trigger a refresh across all listening widgets (e.g. after
  /// clearing cache or history).
  void refresh() {
    notifyListeners();
  }
}
