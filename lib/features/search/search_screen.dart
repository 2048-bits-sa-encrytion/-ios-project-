import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/constants/tool_registry.dart';
import '../../core/models/osint_models.dart';

/// Global search across all 300+ tools.
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _controller = TextEditingController();
  String _query = '';

  List<OsintTool> get _results {
    if (_query.isEmpty) return const [];
    final q = _query.toLowerCase();
    return allTools.where((t) {
      return t.name.toLowerCase().contains(q) ||
          t.description.toLowerCase().contains(q) ||
          t.id.toLowerCase().contains(q);
    }).toList();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Tools'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: TextField(
                controller: _controller,
                autofocus: true,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  hintText: 'Search all tools…',
                  prefixIcon: const Icon(Icons.search, size: 20),
                ),
              ),
            ),
            if (_query.isNotEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                child: Text(
                  '${_results.length} result(s) for "$_query"',
                  style: AppTextTheme.caption(),
                ),
              ),
            Expanded(
              child: _query.isEmpty
                  ? const Center(
                      child: Text(
                        'Type to search across all tools',
                        style: TextStyle(color: Colors.grey),
                      ),
                    )
                  : _results.isEmpty
                      ? const Center(
                          child: Text(
                            'No tools found',
                            style: TextStyle(color: Colors.grey),
                          ),
                        )
                      : ListView.builder(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md),
                          itemCount: _results.length,
                          itemBuilder: (context, index) {
                            final tool = _results[index];
                            return ListTile(
                              leading: Icon(tool.icon, color: AppColors.brand, size: 22),
                              title: Text(tool.name),
                              subtitle: Text(tool.description,
                                  style: AppTextTheme.caption(),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis),
                              trailing: const Icon(
                                Icons.chevron_right,
                                size: 18,
                                color: AppColors.textTertiary,
                              ),
                              onTap: () {
                                Navigator.pop(context);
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
