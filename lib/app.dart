import 'package:flutter/material.dart';

import 'core/constants/app_constants.dart';
import 'core/providers/app_provider.dart';
import 'core/services/storage_service.dart';
import 'features/home/home_screen.dart';
import 'features/category/category_screen.dart';
import 'features/tool/tool_screen.dart';
import 'features/search/search_screen.dart';
import 'features/favorites/favorites_screen.dart';
import 'features/history/history_screen.dart';
import 'features/security/security_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tool/tool_result_screen.dart';
import 'core/models/osint_models.dart';

class OsintApp extends StatefulWidget {
  final StorageService storage;
  final AppProvider provider;

  const OsintApp({
    super.key,
    required this.storage,
    required this.provider,
  });

  @override
  State<OsintApp> createState() => _OsintAppState();
}

class _OsintAppState extends State<OsintApp> {
  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderChanged);
  }

  void _onProviderChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderChanged);
    super.dispose();
  }

  /// Builds a route with slide transition and proper settings passthrough.
  static PageRouteBuilder<T> _route<T>(Widget child, RouteSettings settings) {
    return PageRouteBuilder<T>(
      settings: settings,
      pageBuilder: (_, __, ___) => child,
      transitionsBuilder: (_, animation, __, child) {
        return SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(1, 0),
            end: Offset.zero,
          ).animate(CurvedAnimation(parent: animation, curve: Curves.easeOutCubic)),
          child: child,
        );
      },
      transitionDuration: const Duration(milliseconds: 280),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'OSINT Toolkit',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme(),
      darkTheme: AppTheme.darkTheme(),
      themeMode: widget.provider.themeMode,
      initialRoute: '/',
      onGenerateRoute: (settings) {
        switch (settings.name) {
          case '/':
            return _route(const HomeScreen(), settings);
          case '/category':
            return _route(const CategoryScreen(), settings);
          case '/tool':
            return _route(const ToolScreen(), settings);
          case '/tool-result':
            final args = settings.arguments as Map<String, dynamic>;
            return _route(
              ToolResultScreen(
                tool: args['tool'] as OsintTool,
                result: args['result'] as OsintResult,
                inputValues: args['inputValues'] as Map<String, String>? ?? {},
              ),
              settings,
            );
          case '/search':
            return _route(const SearchScreen(), settings);
          case '/favorites':
            return _route(const FavoritesScreen(), settings);
          case '/history':
            return _route(const HistoryScreen(), settings);
          case '/security':
            return _route(const SecurityScreen(), settings);
          case '/settings':
            return _route(const SettingsScreen(), settings);
          default:
            return _route(const HomeScreen(), settings);
        }
      },
    );
  }
}
