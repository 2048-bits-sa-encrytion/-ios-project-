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
            return MaterialPageRoute(builder: (_) => const HomeScreen());
          case '/category':
            return MaterialPageRoute(builder: (_) => const CategoryScreen());
          case '/tool':
            return MaterialPageRoute(builder: (_) => const ToolScreen());
          case '/tool-result':
            final args = settings.arguments as Map<String, dynamic>;
            return MaterialPageRoute(
              builder: (_) => ToolResultScreen(
                tool: args['tool'] as OsintTool,
                result: args['result'] as OsintResult,
                inputValues: args['inputValues'] as Map<String, String>? ?? {},
              ),
            );
          case '/search':
            return MaterialPageRoute(builder: (_) => const SearchScreen());
          case '/favorites':
            return MaterialPageRoute(builder: (_) => const FavoritesScreen());
          case '/history':
            return MaterialPageRoute(builder: (_) => const HistoryScreen());
          case '/security':
            return MaterialPageRoute(builder: (_) => const SecurityScreen());
          case '/settings':
            return MaterialPageRoute(builder: (_) => const SettingsScreen());
          default:
            return MaterialPageRoute(builder: (_) => const HomeScreen());
        }
      },
    );
  }
}
