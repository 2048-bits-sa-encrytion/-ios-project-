import 'package:flutter/material.dart';

import '../constants/app_constants.dart';
import 'storage_service.dart';

/// Applies the stored theme to a MaterialApp.
ThemeData appTheme(BuildContext context, StorageService storage) {
  final brightness = switch (storage.themeMode) {
    ThemeMode.light => Brightness.light,
    ThemeMode.dark => Brightness.dark,
    ThemeMode.system =>
      MediaQuery.of(context).platformBrightness,
  };

  return brightness == Brightness.dark
      ? AppTheme.darkTheme()
      : AppTheme.lightTheme();
}
