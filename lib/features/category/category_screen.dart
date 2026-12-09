import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/tool_registry.dart';
import '../../core/models/osint_models.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  OsintCategory? _category;
  String _query = '';

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final args = ModalRoute.of(context)?.settings.arguments;
    if (args is OsintCategory) {
      _category = args;
    }
  }

  List<OsintTool> get _filteredTools {
    if (_category == null) return const [];
    var tools = toolsInCategory(_category!.id);
    if (_query.isNotEmpty) {
      final q = _query.toLowerCase();
      tools = tools.where((t) {
        return t.name.toLowerCase().contains(q) ||
            t.description.toLowerCase().contains(q);
      }).toList();
    }
    return tools;
  }

  @override
  Widget build(BuildContext context) {
    if (_category == null) {
      return const Scaffold(
        body: Center(child: Text('Category not found')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(_category!.name),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _category!.name,
                    style: AppTextTheme.h1(),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _category!.description,
                    style: AppTextTheme.caption(),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
              child: TextField(
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search ${_category!.name} tools…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),
            Expanded(
              child: _filteredTools.isEmpty
                  ? const Center(
                      child: Text('No tools match your search',
                          style: TextStyle(color: Colors.grey)),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                      itemCount: _filteredTools.length,
                      itemBuilder: (context, index) {
                        final tool = _filteredTools[index];
                        return ToolListItem(
                          tool: tool,
                          onTap: () {
                            Navigator.pushNamed(
                              context,
                              '/tool',
                              arguments: tool,
                            );
                          },
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A single tool row in a category list.
class ToolListItem extends StatelessWidget {
  final OsintTool tool;
  final VoidCallback onTap;

  const ToolListItem({
    super.key,
    required this.tool,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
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
        title: Text(
          tool.name,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
        ),
        subtitle: Text(
          tool.description,
          style: AppTextTheme.caption(),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.chevron_right, size: 18, color: AppColors.textTertiary),
        onTap: onTap,
      ),
    );
  }
}
