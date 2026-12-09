import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models/osint_models.dart';
import '../../core/services/export_service.dart';

/// Result screen for a single tool run. Shows fields, raw data, and export
/// options (text, JSON, PDF, share sheet).
class ToolResultScreen extends StatefulWidget {
  final OsintTool tool;
  final OsintResult result;
  final Map<String, String> inputValues;

  const ToolResultScreen({
    super.key,
    required this.tool,
    required this.result,
    required this.inputValues,
  });

  @override
  State<ToolResultScreen> createState() => _ToolResultScreenState();
}

class _ToolResultScreenState extends State<ToolResultScreen> {
  bool _showTechnical = false;
  final ExportService _export = ExportService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.tool.name),
        centerTitle: true,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.share_outlined),
            onPressed: _showExportMenu,
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final result = widget.result;

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.md),
      children: [
        // Header
        Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: _statusColor(result).withOpacity( 0.12),
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Icon(
                _statusIcon(result),
                color: _statusColor(result),
                size: 24,
              ),
            ),
            const SizedBox(width: AppSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.tool.name,
                    style: AppTextTheme.h2().copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    '${widget.tool.category}  •  ${_executedAtText(result)}',
                    style: AppTextTheme.caption(),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.lg),

        // Status badge
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          decoration: BoxDecoration(
            color: _statusColor(result).withOpacity( 0.1),
            borderRadius: BorderRadius.circular(AppRadius.sm),
            border: Border.all(
              color: _statusColor(result).withOpacity( 0.3),
              width: 1,
            ),
          ),
          child: Text(
            _statusText(result),
            style: TextStyle(
              color: _statusColor(result),
              fontWeight: FontWeight.w600,
              fontSize: 12,
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),

        // Summary
        if (result.summary != null && result.summary!.isNotEmpty) ...[
          Text(
            'Summary',
            style: AppTextTheme.label(),
          ),
          const SizedBox(height: AppSpacing.xs),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.surfaceVariant,
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
            child: Text(
              result.summary!,
              style: AppTextTheme.body(),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Input values
        if (widget.inputValues.isNotEmpty &&
            widget.inputValues.values.any((v) => v.isNotEmpty)) ...[
          Text(
            'Input',
            style: AppTextTheme.label(),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...widget.inputValues.entries.map((e) {
            if (e.value.isEmpty) return const SizedBox.shrink();
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.xs),
              child: ResultFieldWidget(
                label: e.key,
                value: e.value,
              ),
            );
          }).toList(),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Result fields
        if (result.fields.isNotEmpty) ...[
          Text(
            'Results',
            style: AppTextTheme.label(),
          ),
          const SizedBox(height: AppSpacing.xs),
          ...result.fields.map((f) {
            if (f.isKey) {
              return Padding(
                padding: const EdgeInsets.only(top: AppSpacing.sm, bottom: AppSpacing.xs),
                child: Text(
                  f.label,
                  style: AppTextTheme.h3().copyWith(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                  ),
                ),
              );
            }
            return Padding(
              padding: const EdgeInsets.only(bottom: AppSpacing.sm),
              child: ResultFieldWidget(
                label: f.label,
                value: f.value,
                copyable: f.copyable,
              ),
            );
          }).toList(),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Error message
        if (result.errorMessage != null && result.errorMessage!.isNotEmpty) ...[
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(AppSpacing.md),
            decoration: BoxDecoration(
              color: AppColors.error.withOpacity( 0.08),
              borderRadius: BorderRadius.circular(AppRadius.md),
              border: Border.all(
                color: AppColors.error.withOpacity( 0.2),
                width: 1,
              ),
            ),
            child: Text(
              result.errorMessage!,
              style: AppTextTheme.body().copyWith(
                color: AppColors.error,
              ),
            ),
          ),
          const SizedBox(height: AppSpacing.lg),
        ],

        // Raw data toggle
        if (result.rawText != null && result.rawText!.isNotEmpty) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Raw Data',
                style: AppTextTheme.label(),
              ),
              TextButton(
                onPressed: () => setState(() => _showTechnical = !_showTechnical),
                child: Text(
                  _showTechnical ? 'Hide' : 'Show technical details',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.xs),
          if (_showTechnical)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(AppSpacing.md),
              decoration: BoxDecoration(
                color: AppColors.surfaceVariant,
                borderRadius: BorderRadius.circular(AppRadius.md),
              ),
              child: Text(
                result.rawText!,
                style: const TextStyle(
                  fontFamily: 'monospace',
                  fontSize: 11,
                  height: 1.4,
                ),
              ),
            ),
          const SizedBox(height: AppSpacing.lg),
        ],

        const SizedBox(height: AppSpacing.xxl),
      ],
    );
  }

  void _showExportMenu() {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Export',
              style: AppTextTheme.h3(),
            ),
            const SizedBox(height: AppSpacing.lg),
            _exportOption(context, 'Plain Text', ExportFormat.text, Icons.description_outlined),
            _exportOption(context, 'JSON', ExportFormat.json, Icons.code_outlined),
            _exportOption(context, 'PDF Report', ExportFormat.pdf, Icons.picture_as_pdf_outlined),
            const SizedBox(height: AppSpacing.lg),
          ],
        ),
      ),
    );
  }

  Widget _exportOption(BuildContext context, String label, ExportFormat format, IconData icon) {
    return ListTile(
      leading: Icon(icon, size: 22, color: AppColors.brand),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.w500)),
      onTap: () {
        Navigator.pop(context);
        _export.exportAndShare(
          result: widget.result,
          format: format,
          context: context,
        );
      },
    );
  }

  Color _statusColor(OsintResult result) {
    switch (result.status) {
      case OsintResultStatus.success:
        return AppColors.success;
      case OsintResultStatus.notFound:
        return AppColors.info;
      case OsintResultStatus.failure:
        return AppColors.warn;
    }
  }

  IconData _statusIcon(OsintResult result) {
    switch (result.status) {
      case OsintResultStatus.success:
        return Icons.check_circle_outline;
      case OsintResultStatus.notFound:
        return Icons.info_outline;
      case OsintResultStatus.failure:
        return Icons.error_outline;
    }
  }

  String _statusText(OsintResult result) {
    switch (result.status) {
      case OsintResultStatus.success:
        return 'Success';
      case OsintResultStatus.notFound:
        return 'No results';
      case OsintResultStatus.failure:
        return 'Source unavailable';
    }
  }

  String _executedAtText(OsintResult result) {
    final now = DateTime.now();
    final diff = now.difference(result.executedAt);
    if (diff.inSeconds < 60) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }
}

/// A result field with optional copy button.
class ResultFieldWidget extends StatelessWidget {
  final String label;
  final String value;
  final bool copyable;

  const ResultFieldWidget({
    super.key,
    required this.label,
    required this.value,
    this.copyable = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(
            label,
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Expanded(
          child: Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: AppTextTheme.body(),
                ),
              ),
              if (copyable)
                IconButton(
                  icon: const Icon(Icons.copy, size: 18),
                  onPressed: () {
                    Clipboard.setData(ClipboardData(text: value));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Copied to clipboard'),
                        duration: Duration(seconds: 1),
                      ),
                    );
                  },
                ),
            ],
          ),
        ),
      ],
    );
  }
}
