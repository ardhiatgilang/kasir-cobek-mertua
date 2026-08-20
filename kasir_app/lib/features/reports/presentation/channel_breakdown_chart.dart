import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/channel_labels.dart';
import '../../../core/utils/chart_colors.dart';
import '../../../core/utils/currency_formatter.dart';
import '../domain/report_models.dart';

/// Donut chart for revenue-by-channel — categorical color assigned by channel
/// identity (fixed order, never by rank), with a legend since there can be
/// more series than fit as direct labels.
class ChannelBreakdownChart extends StatelessWidget {
  const ChannelBreakdownChart({super.key, required this.items});

  final List<ChannelBreakdown> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const SizedBox(height: 160, child: Center(child: Text('Belum ada data.')));
    }

    final total = items.fold<double>(0, (sum, e) => sum + e.totalRevenue);

    return Column(
      children: [
        SizedBox(
          height: 180,
          child: PieChart(
            PieChartData(
              sectionsSpace: 2,
              centerSpaceRadius: 48,
              sections: [
                for (final item in items)
                  PieChartSectionData(
                    value: item.totalRevenue,
                    color: channelChartColor(item.channel),
                    radius: 36,
                    // Direct labels only where the slice is wide enough to hold text.
                    title: total > 0 && (item.totalRevenue / total) >= 0.08
                        ? '${(item.totalRevenue / total * 100).round()}%'
                        : '',
                    titleStyle: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 12,
          runSpacing: 6,
          children: [
            for (final item in items)
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(color: channelChartColor(item.channel), shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${channelLabel(item.channel)} • ${formatRupiah(item.totalRevenue)}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
          ],
        ),
      ],
    );
  }
}
