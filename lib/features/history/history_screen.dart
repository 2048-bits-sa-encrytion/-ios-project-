import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/tool_registry.dart';
import '../../core/services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  late final StorageService _storage;
  List<Map<String, dynamic>> _history = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _storage = StorageService();
    _load();
  }

  Future<void> _load() async {
    final history = _storage.history;
    if (mounted) setState(() => _history = history);
  }

  Future<void> _clear() async {
    await _storage.clearHistory();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Recent History'),
        centerTitle: true,
        elevation: 0,
        actions: [
          if (_history.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_outline),
              onPressed: () {
                _clear();
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('History cleared')),
                );
              },
            ),
        ],
      ),
      body: SafeArea(
        child: _history.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.access_time, size: 64, color: AppColors.textTertiary),
                    SizedBox(height: 16),
                    Text('No recent lookups',
                        style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _history.length,
                itemBuilder: (context, index) {
                  final item = _history[index];
                  final tool = toolById[item['toolId'] as String? ?? ''];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.surfaceVariant,
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(tool?.icon ?? Icons.search,
                            size: 22, color: AppColors.textTertiary),
                      ),
                      title: Text(item['toolName'] ?? 'Unknown tool',
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 14)),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(item['category'] ?? '',
                              style: AppTextTheme.caption()),
                          const SizedBox(height: 4),
                          Text(item['input'] ?? '',
                              style: AppTextTheme.caption(),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis),
                        ],
                      ),
                      trailing: Text(
                        _formatTime(item['executedAt']),
                        style: AppTextTheme.caption(),
                      ),
                      onTap: () {
                        if (tool != null) {
                          Navigator.pushNamed(
                            context,
                            '/tool',
                            arguments: tool,
                          );
                        }
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }

  String _formatTime(dynamic iso) {
    if (iso == null) return '';
    try {
      final date = DateTime.parse(iso);
      final now = DateTime.now();
      final diff = now.difference(date);
      if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
      if (diff.inHours < 24) return '${diff.inHours}h ago';
      return '${date.month}/${date.day}';
    } catch (_) {
      return '';
    }
  }
}
