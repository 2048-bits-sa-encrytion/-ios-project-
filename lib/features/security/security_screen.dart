import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/constants/app_constants.dart';
import '../../core/models/osint_models.dart';
import '../../core/services/security_monitor_service.dart';
import '../../core/services/storage_service.dart';

/// On-device network security monitor screen.
///
/// Runs entirely on the device. iOS restricts direct ARP table / MAC address
/// access without special entitlements, so this monitor uses reachability,
/// DNS, and connectivity signals while the app is open — and is honest about
/// those limits in the UI.
class SecurityScreen extends StatefulWidget {
  const SecurityScreen({super.key});

  @override
  State<SecurityScreen> createState() => _SecurityScreenState();
}

class _SecurityScreenState extends State<SecurityScreen> {
  final SecurityMonitorService _monitor = SecurityMonitorService();
  final StorageService _storage = StorageService();

  bool _monitoring = false;
  Map<String, dynamic> _status = {};
  List<SecurityEvent> _events = [];
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    _load();
    _startPeriodicRefresh();
  }

  @override
  void dispose() {
    _refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    final events = _storage.securityEvents;
    final status = await _monitor.arpSpoofStatus();
    if (mounted) {
      setState(() {
        _events = events;
        _status = status;
        _monitoring = status['monitoring'] ?? false;
      });
    }
  }

  void _startPeriodicRefresh() {
    _refreshTimer = Timer.periodic(const Duration(seconds: 30), (_) {
      _load();
    });
  }

  Future<void> _toggleMonitoring() async {
    if (_monitoring) {
      _monitor.stopMonitoring();
    } else {
      _monitor.startMonitoring();
    }
    await Future.delayed(const Duration(milliseconds: 500));
    _load();
  }

  Future<void> _clearLog() async {
    await _storage.clearSecurityLog();
    _load();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Security Monitor'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: Column(
          children: [
            // Monitoring toggle card
            Card(
              margin: const EdgeInsets.all(AppSpacing.md),
              child: ListTile(
                leading: Container(
                  width: 48,
                  height: 48,
                  decoration: BoxDecoration(
                    color: _monitoring
                        ? AppColors.success.withOpacity( 0.15)
                        : AppColors.textTertiary.withOpacity( 0.1),
                    borderRadius: BorderRadius.circular(AppRadius.md),
                  ),
                  child: Icon(
                    _monitoring ? Icons.security : Icons.security_outlined,
                    color: _monitoring ? AppColors.success : AppColors.textTertiary,
                    size: 26,
                  ),
                ),
                title: Text(
                  'Security Monitoring',
                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 16),
                ),
                subtitle: Text(
                  _monitoring
                      ? 'Running while app is open'
                      : 'Tap to start on-device monitoring',
                  style: AppTextTheme.caption(),
                ),
                trailing: Switch(
                  value: _monitoring,
                  onChanged: (_) => _toggleMonitoring(),
                  activeColor: AppColors.brand,
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.sm),

            // Status summary
            Expanded(
              child: _status.isEmpty
                  ? const Center(child: CircularProgressIndicator())
                  : ListView(
                      padding: const EdgeInsets.all(AppSpacing.md),
                      children: [
                        Text('Status',
                            style: AppTextTheme.label()),
                        const SizedBox(height: AppSpacing.xs),
                        _statusRow(context, 'Gateway Reachable',
                            _status['gatewayReachable'] ?? false,
                            Icons.router),
                        _statusRow(context, 'DNS Resolution',
                            _status['dnsOk'] ?? false,
                            Icons.dns),
                        const SizedBox(height: AppSpacing.lg),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppSpacing.md),
                          decoration: BoxDecoration(
                            color: AppColors.surfaceVariant,
                            borderRadius: BorderRadius.circular(AppRadius.md),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('About this monitor',
                                  style: AppTextTheme.label()),
                              const SizedBox(height: AppSpacing.xs),
                              Text(
                                _status['note'] ??
                                    'On-device security checks run while the app is open.',
                                style: AppTextTheme.body(),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: AppSpacing.lg),
                        Text('Security Events',
                            style: AppTextTheme.label()),
                        const SizedBox(height: AppSpacing.xs),
                        if (_events.isEmpty)
                          Text('No events logged yet',
                              style: AppTextTheme.caption())
                        else
                          ..._events.map((e) => SecurityEventTile(
                                event: e,
                                onResolved: () {
                                  _storage.markEventResolved(e.id);
                                  _load();
                                },
                              )),
                        const SizedBox(height: AppSpacing.lg),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton(
                            onPressed: _clearLog,
                            child: const Text('Clear log'),
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _statusRow(BuildContext context, String label, bool ok, IconData icon) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: Row(
        children: [
          Icon(icon, size: 20, color: AppColors.textTertiary),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(label, style: AppTextTheme.body()),
          ),
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: ok ? AppColors.success : AppColors.warn,
              shape: BoxShape.circle,
            ),
          ),
        ],
      ),
    );
  }
}

/// A single security event row.
class SecurityEventTile extends StatelessWidget {
  final SecurityEvent event;
  final VoidCallback onResolved;

  const SecurityEventTile({
    super.key,
    required this.event,
    required this.onResolved,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      child: ListTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: AppColors.warn.withOpacity( 0.1),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: const Icon(Icons.warning_amber, color: AppColors.warn, size: 22),
        ),
        title: Text(event.title,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            Text(event.description, style: AppTextTheme.caption()),
            const SizedBox(height: 4),
            Text(
              '${event.timestamp.hour}:${event.timestamp.minute.toString().padLeft(2, '0')}',
              style: AppTextTheme.caption().copyWith(
                fontSize: 11,
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
        trailing: event.resolved
            ? const Icon(Icons.check_circle, color: AppColors.success, size: 20)
            : IconButton(
                icon: const Icon(Icons.block, size: 18, color: AppColors.warn),
                onPressed: onResolved,
              ),
      ),
    );
  }
}
