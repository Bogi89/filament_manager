import '../common/monitoring_format.dart';
import 'package:flutter/material.dart';
import '../../models/monitoring_financial.dart';
import '../../models/monitoring_overview.dart';
import '../common/monitoring_metric_card.dart';
import '../common/monitoring_metric_grid.dart';
import '../common/monitoring_section_card.dart';

class MonitoringFinancialSection extends StatefulWidget {
  const MonitoringFinancialSection({
    super.key,
    required this.overview,
    required this.title,
    required this.labels,
    required this.scopeDescription,
    required this.unavailableLabel,
  });
  final MonitoringOverview overview;
  final String title;
  final Map<String, String> labels;
  final String scopeDescription;
  final String unavailableLabel;

  @override
  State<MonitoringFinancialSection> createState() =>
      _MonitoringFinancialSectionState();
}

class _MonitoringFinancialSectionState
    extends State<MonitoringFinancialSection> {
  String _period = 'total';
  String label(String key) => widget.labels[key] ?? key;
  String? money(int? cents, String? currency) =>
      MonitoringFormat.money(cents, currency);

  @override
  Widget build(BuildContext context) {
    if (!widget.overview.enabled) return const SizedBox.shrink();
    final financial = widget.overview.operational?.financial;
    final cohorts = financial?.purchaseCohorts;
    final periods = <String, MonitoringPurchaseTotals?>{
      'total': financial?.totals,
      'today': cohorts?.today,
      'yesterday': cohorts?.yesterday,
      'last7Days': cohorts?.last7Days,
      'last30Days': cohorts?.last30Days,
      'currentMonth': cohorts?.currentMonth,
      'undated': financial?.undated,
    };
    final totals = periods[_period];
    final currency = financial?.currency;
    final groups = <String, MonitoringPurchaseBucket?>{
      'paddleLive': totals?.paddleLive,
      'googlePlayNonTest': totals?.googlePlayNonTest,
      'googlePlayUnclassified': totals?.googlePlayUnclassified,
    };
    return MonitoringSectionCard(
      title: widget.title,
      description: widget.scopeDescription,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Wrap(
            spacing: 8,
            runSpacing: 4,
            children: [
              for (final period in periods.keys)
                ChoiceChip(
                  label: Text(label(period)),
                  selected: _period == period,
                  onSelected: (_) => setState(() => _period = period),
                ),
            ],
          ),
          const SizedBox(height: 12),
          MonitoringMetricCard(
            key: const ValueKey('combinedGrossAmountCents'),
            label: label('combinedGrossAmountCents'),
            value: money(totals?.combinedGrossAmountCents, currency),
            unavailableLabel: widget.unavailableLabel,
          ),
          for (final group in groups.entries) ...[
            const SizedBox(height: 16),
            Text(
              label(group.key),
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            MonitoringMetricGrid(
              children: [
                for (final metric in <String, String?>{
                  'count': MonitoringFormat.count(group.value?.count),
                  'grossAmountCents': money(
                    group.value?.grossAmountCents,
                    currency,
                  ),
                  'monthly': MonitoringFormat.count(group.value?.monthly),
                  'yearly': MonitoringFormat.count(group.value?.yearly),
                  'unclassifiedPlan': MonitoringFormat.count(
                    group.value?.unclassifiedPlan,
                  ),
                  if (group.key == 'paddleLive') ...{
                    'recordedRefundAmountCents': money(
                      group.value?.recordedRefundAmountCents,
                      currency,
                    ),
                    'refundedPurchaseCount': MonitoringFormat.count(
                      group.value?.refundedPurchaseCount,
                    ),
                    'recordedRefundAdjustmentCount': MonitoringFormat.count(
                      group.value?.recordedRefundAdjustmentCount,
                    ),
                    'refundAdjustmentCountUnknownPurchases':
                        MonitoringFormat.count(
                          group.value?.refundAdjustmentCountUnknownPurchases,
                        ),
                    'amountAfterRecordedRefundsCents': money(
                      group.value?.amountAfterRecordedRefundsCents,
                      currency,
                    ),
                  },
                }.entries)
                  MonitoringMetricCard(
                    key: ValueKey('${group.key}.${metric.key}'),
                    label: label(metric.key),
                    value: metric.value,
                    unavailableLabel: widget.unavailableLabel,
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Text(label('purchaseDateBasis')),
          Text(label('googlePlayTariffValues')),
          Text(label('refundDatesUnavailable')),
          Text(label('googlePlayRefundsUnavailable')),
          Text(label('notPayouts')),
        ],
      ),
    );
  }
}
