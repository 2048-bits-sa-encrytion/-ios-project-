import 'tool_registry_part1.dart';
import 'tool_registry_part2.dart';
import 'tool_registry_part3.dart';
import 'tool_registry_part4.dart';
import 'tool_registry_part5.dart';
import 'tool_registry_part6.dart';
import 'tool_registry_part7.dart';
import 'tool_registry_part8.dart';
import 'tool_registry_part9.dart';
import 'tool_registry_part10.dart';
import 'tool_registry_part11.dart';
import 'tool_registry_part12.dart';
import '../models/osint_models.dart';
import 'tool_categories.dart';

/// All tool lists keyed by category id.
final Map<String, List<OsintTool>> _toolsByCategory = {
  'website_domain': websiteDomainTools,
  'ip': ipTools,
  'geo_location': geoLocationTools,
  'username': usernameTools,
  'email': emailTools,
  'phone': phoneTools,
  'social_profile': socialProfileTools,
  'hash_file': hashFileTools,
  'network_dns': networkDnsTools,
  'security_threat': securityThreatTools,
  'utility': utilityTools,
  'security_monitor': securityMonitorTools,
};

/// All tools flattened into a single list.
final List<OsintTool> allTools = _toolsByCategory.values.expand((t) => t).toList();

/// All tools keyed by their id for O(1) lookup.
final Map<String, OsintTool> toolById = {
  for (final tool in allTools) tool.id: tool,
};

/// Get all tools in a category, preserving definition order.
List<OsintTool> toolsInCategory(String categoryId) {
  return _toolsByCategory[categoryId] ?? const [];
}

/// Total tool count across all categories.
int get toolCount => allTools.length;

/// Verify every tool has a unique id and valid category.
void validateRegistry() {
  final ids = <String>{};
  for (final tool in allTools) {
    if (!ids.add(tool.id)) {
      throw ArgumentError('Duplicate tool id: ${tool.id}');
    }
    if (categoryById(tool.category) == null) {
      throw ArgumentError('Unknown category: ${tool.category} for tool ${tool.id}');
    }
  }
}
