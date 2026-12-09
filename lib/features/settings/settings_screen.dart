import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models/osint_models.dart';
import '../../core/services/storage_service.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final StorageService _storage;
  ThemeMode _themeMode = ThemeMode.system;
  ExportFormat _exportFormat = ExportFormat.text;
  bool _cacheEnabled = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _storage = StorageService();
    _themeMode = _storage.themeMode;
    _exportFormat = _storage.defaultExportFormat;
    _cacheEnabled = _storage.cacheEnabled;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: ListView(
          children: [
            // Theme
            SectionHeader(title: 'Appearance'),
            ListTile(
              leading: const Icon(Icons.light_mode, size: 22),
              title: const Text('Light'),
              trailing: Radio<ThemeMode>(
                value: ThemeMode.light,
                groupValue: _themeMode,
                onChanged: (v) => _setTheme(v!),
                activeColor: AppColors.brand,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.dark_mode, size: 22),
              title: const Text('Dark'),
              trailing: Radio<ThemeMode>(
                value: ThemeMode.dark,
                groupValue: _themeMode,
                onChanged: (v) => _setTheme(v!),
                activeColor: AppColors.brand,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.device_unknown, size: 22),
              title: const Text('System'),
              trailing: Radio<ThemeMode>(
                value: ThemeMode.system,
                groupValue: _themeMode,
                onChanged: (v) => _setTheme(v!),
                activeColor: AppColors.brand,
              ),
            ),
            const Divider(),

            // Default export format
            SectionHeader(title: 'Export'),
            ListTile(
              leading: const Icon(Icons.description_outlined, size: 22),
              title: const Text('Plain Text'),
              trailing: Radio<ExportFormat>(
                value: ExportFormat.text,
                groupValue: _exportFormat,
                onChanged: (v) => _setExport(v!),
                activeColor: AppColors.brand,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.code_outlined, size: 22),
              title: const Text('JSON'),
              trailing: Radio<ExportFormat>(
                value: ExportFormat.json,
                groupValue: _exportFormat,
                onChanged: (v) => _setExport(v!),
                activeColor: AppColors.brand,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.picture_as_pdf_outlined, size: 22),
              title: const Text('PDF Report'),
              trailing: Radio<ExportFormat>(
                value: ExportFormat.pdf,
                groupValue: _exportFormat,
                onChanged: (v) => _setExport(v!),
                activeColor: AppColors.brand,
              ),
            ),
            const Divider(),

            // Cache
            SectionHeader(title: 'Data'),
            ListTile(
              leading: const Icon(Icons.data_usage_outlined, size: 22),
              title: const Text('Cache results locally'),
              subtitle: const Text('Repeat lookups load instantly'),
              trailing: Switch(
                value: _cacheEnabled,
                onChanged: (v) => _setCache(v),
                activeColor: AppColors.brand,
              ),
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline, size: 22),
              title: const Text('Clear cache'),
              onTap: () async {
                await _storage.clearCache();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Cache cleared')),
                );
              },
            ),
            ListTile(
              leading: const Icon(Icons.history, size: 22),
              title: const Text('View history'),
              onTap: () => Navigator.pushNamed(context, '/history'),
            ),
            ListTile(
              leading: const Icon(Icons.security, size: 22),
              title: const Text('View security log'),
              onTap: () => Navigator.pushNamed(context, '/security'),
            ),
            const Divider(),

            // About
            SectionHeader(title: 'About'),
            ListTile(
              leading: const Icon(Icons.info_outline, size: 22),
              title: const Text('OSINT Toolkit'),
              subtitle: const Text('Version 1.0.0'),
            ),
            ListTile(
              leading: const Icon(Icons.policy_outlined, size: 22),
              title: const Text('Privacy'),
              subtitle: const Text('All lookups run on-device or via free public APIs.'),
            ),
            ListTile(
              leading: const Icon(Icons.bug_report_outlined, size: 22),
              title: const Text('Report issue'),
              onTap: () {},
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _setTheme(ThemeMode mode) async {
    await _storage.setThemeMode(mode);
    setState(() => _themeMode = mode);
  }

  Future<void> _setExport(ExportFormat format) async {
    await _storage.setDefaultExportFormat(format);
    setState(() => _exportFormat = format);
  }

  Future<void> _setCache(bool enabled) async {
    await _storage.setCacheEnabled(enabled);
    setState(() => _cacheEnabled = enabled);
  }
}

class SectionHeader extends StatelessWidget {
  final String title;
  const SectionHeader({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: AppColors.textSecondary,
          letterSpacing: 0.5,
        ),
      ),
    );
  }
}
