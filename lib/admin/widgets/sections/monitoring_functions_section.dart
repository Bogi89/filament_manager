import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';

import '../../models/monitoring_overview.dart';
import '../../models/monitoring_usage.dart';
import '../common/monitoring_section_card.dart';

const monitoringFunctionGroups = <String, List<String>>{
  'lifecycle': ['app_started', 'app_resumed', 'guest_started'],
  'accounts': [
    'registration_opened',
    'registration_attempted',
    'registration_completed',
    'email_verified',
    'login_opened',
    'login_completed',
  ],
  'filaments': ['filament_added', 'filament_updated', 'filament_deleted'],
  'spools': ['spool_added', 'spool_deleted'],
  'calculator': ['calculation_completed'],
  'jobs': [
    'print_job_save_attempted',
    'print_job_saved',
    'print_job_save_failed',
    'print_job_updated',
    'print_job_deleted',
  ],
  'premium': [
    'trial_started',
    'trial_expired',
    'premium_page_opened',
    'premium_purchase_started',
    'premium_purchase_completed',
  ],
};

class MonitoringFunctionsSection extends StatelessWidget {
  const MonitoringFunctionsSection({
    super.key,
    required this.overview,
    required this.title,
    required this.description,
    required this.groupLabels,
    required this.eventLabels,
    required this.screenLabels,
    required this.unavailableLabel,
    this.platformBreakdown = false,
  });

  final MonitoringOverview overview;
  final String title;
  final String description;
  final Map<String, String> groupLabels;
  final Map<String, String> eventLabels;
  final Map<String, String> screenLabels;
  final String unavailableLabel;
  final bool platformBreakdown;

  Widget _metric(String label, int? count) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            MonitoringFormat.count(count) ?? unavailableLabel,
            textAlign: TextAlign.end,
          ),
        ),
      ],
    ),
  );

  int? _count(Map<String, int?>? counts, String key) {
    if (counts == null) {
      return null;
    }
    return counts.containsKey(key) ? counts[key] : 0;
  }

  int? _platformCount(String platform, String key, {required bool screen}) {
    final usage = overview.platforms?[platform];
    if (screen) {
      return _count(usage?.screenViews, key);
    }
    return _count(usage?.events, key);
  }

  Widget _breakdown(String key, {bool screen = false}) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        for (final platform in ['web', 'android'])
          Text(
            '${platform == 'web' ? 'Web' : 'Android'}: ${MonitoringFormat.count(_platformCount(platform, key, screen: screen)) ?? unavailableLabel}',
          ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    if (!overview.enabled) {
      return const SizedBox.shrink();
    }
    final usage = overview.usage;
    return MonitoringSectionCard(
      title: title,
      description: description,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ExpansionTile(
            title: Text(groupLabels['screens'] ?? 'screens'),
            children: [
              _metric(
                eventLabels['screen_viewed'] ?? 'screen_viewed',
                _count(usage?.events, 'screen_viewed'),
              ),
              if (platformBreakdown) _breakdown('screen_viewed'),
              for (final screen in monitoringScreens) ...[
                _metric(
                  screenLabels[screen] ?? screen,
                  _count(usage?.screenViews, screen),
                ),
                if (platformBreakdown) _breakdown(screen, screen: true),
              ],
            ],
          ),
          for (final group in monitoringFunctionGroups.entries)
            ExpansionTile(
              title: Text(groupLabels[group.key] ?? group.key),
              children: [
                for (final event in group.value) ...[
                  _metric(
                    eventLabels[event] ?? event,
                    _count(usage?.events, event),
                  ),
                  if (platformBreakdown) _breakdown(event),
                ],
              ],
            ),
        ],
      ),
    );
  }
}
