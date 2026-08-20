import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';
import '../domain/report_models.dart';

/// Single-series line chart for the daily revenue trend — one hue (the brand
/// green), thin 2px line, rounded markers, gridlines recessive vs. the line.
class SalesTrendChart extends StatelessWidget {
  const SalesTrendChart({super.key, required this.points, this.isCurved = false});

  final List<SalesPoint> points;
  final bool isCurved;

  @override
  Widget build(BuildContext context) {
    if (points.isEmpty) {
      return const SizedBox(height: 160, child: Center(child: Text('Belum ada data.')));
    }

    final color = Theme.of(context).colorScheme.primary;
    final maxY = points.map((p) => p.totalRevenue).reduce((a, b) => a > b ? a : b);
    final gridColor = Theme.of(context).colorScheme.outlineVariant;

    return SizedBox(
      height: 200,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY <= 0 ? 1 : maxY * 1.2,
          gridData: FlGridData(
            drawVerticalLine: false,
            horizontalInterval: (maxY <= 0 ? 1 : maxY * 1.2) / 4,
            getDrawingHorizontalLine: (_) => FlLine(color: gridColor, strokeWidth: 1),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            leftTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 42,
                interval: (maxY <= 0 ? 1 : maxY * 1.2) / 4,
                getTitlesWidget: (value, meta) => Text(
                  _compactRupiah(value),
                  style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant),
                ),
              ),
            ),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                reservedSize: 28,
                getTitlesWidget: (value, meta) {
                  final index = value.toInt();
                  if (index < 0 || index >= points.length) return const SizedBox.shrink();
                  // Thin out labels so they don't collide on longer ranges.
                  final step = (points.length / 6).ceil().clamp(1, points.length);
                  if (index % step != 0) return const SizedBox.shrink();
                  final label = points[index].period;
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      label.length > 5 ? label.substring(5) : label,
                      style: TextStyle(fontSize: 10, color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                  );
                },
              ),
            ),
          ),
          lineTouchData: LineTouchData(
            touchTooltipData: LineTouchTooltipData(
              getTooltipItems: (spots) => spots.map((spot) {
                final point = points[spot.x.toInt()];
                return LineTooltipItem(
                  '${point.period}\n${formatRupiah(point.totalRevenue)}',
                  const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                );
              }).toList(),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: [
                for (var i = 0; i < points.length; i++) FlSpot(i.toDouble(), points[i].totalRevenue),
              ],
              isCurved: isCurved,
              color: color,
              barWidth: 2,
              dotData: FlDotData(
                show: points.length <= 14,
                getDotPainter: (spot, percent, bar, index) =>
                    FlDotCirclePainter(radius: 4, color: color, strokeWidth: 0),
              ),
              belowBarData: BarAreaData(show: true, color: color.withValues(alpha: 0.08)),
            ),
          ],
        ),
      ),
    );
  }

  String _compactRupiah(double value) {
    if (value >= 1000000) return '${(value / 1000000).toStringAsFixed(1)}jt';
    if (value >= 1000) return '${(value / 1000).toStringAsFixed(0)}rb';
    return value.toStringAsFixed(0);
  }
}
