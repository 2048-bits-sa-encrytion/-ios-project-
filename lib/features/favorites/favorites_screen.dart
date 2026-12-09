import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/tool_registry.dart';
import '../../core/models/osint_models.dart';
import '../../core/services/storage_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  late final StorageService _storage;
  List<String> _favoriteIds = [];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _storage = StorageService();
    _load();
  }

  Future<void> _load() async {
    final ids = _storage.favorites;
    if (mounted) setState(() => _favoriteIds = ids);
  }

  List<OsintTool> get _favoriteTools {
    return _favoriteIds
        .map((id) => toolById[id])
        .whereType<OsintTool>()
        .toList();
  }

  Future<void> _toggle(String toolId) async {
    await _storage.toggleFavorite(toolId);
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Favorites'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: _favoriteTools.isEmpty
            ? const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.star_border, size: 64, color: AppColors.textTertiary),
                    SizedBox(height: 16),
                    Text('No favorite tools yet',
                        style: TextStyle(color: AppColors.textSecondary)),
                    SizedBox(height: 8),
                    Text('Tap the star on a tool to pin it here',
                        style: TextStyle(color: AppColors.textTertiary, fontSize: 13)),
                  ],
                ),
              )
            : ListView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                itemCount: _favoriteTools.length,
                itemBuilder: (context, index) {
                  final tool = _favoriteTools[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    child: ListTile(
                      leading: Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: AppColors.brand.withOpacity( 0.1),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(tool.icon, color: AppColors.brand, size: 22),
                      ),
                      title: Text(tool.name,
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, fontSize: 15)),
                      subtitle: Text(tool.description,
                          style: AppTextTheme.caption(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.star, color: Colors.amber, size: 20),
                            onPressed: () => _toggle(tool.id),
                          ),
                          const Icon(Icons.chevron_right,
                              size: 18, color: AppColors.textTertiary),
                        ],
                      ),
                      onTap: () {
                        Navigator.pushNamed(
                          context,
                          '/tool',
                          arguments: tool,
                        );
                      },
                    ),
                  );
                },
              ),
      ),
    );
  }
}
