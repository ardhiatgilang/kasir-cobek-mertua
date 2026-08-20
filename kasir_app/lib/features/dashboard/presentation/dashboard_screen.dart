import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../ingredients/presentation/stock_tile.dart';
import '../../order_history/presentation/order_history_screen.dart';
import '../../reports/presentation/income_today_screen.dart';
import '../../stock/presentation/daily_stock_screen.dart';

final _dashboardSummaryProvider =
    FutureProvider.autoDispose((ref) => ref.watch(reportRepositoryProvider).dashboardSummary());

final _dashboardStockProvider =
    FutureProvider.autoDispose((ref) => ref.watch(ingredientRepositoryProvider).list());

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final summaryAsync = ref.watch(_dashboardSummaryProvider);
    final stockAsync = ref.watch(_dashboardStockProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard'),
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_none),
            onPressed: () {},
          ),
          const SizedBox(width: 4),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(_dashboardSummaryProvider);
          ref.invalidate(_dashboardStockProvider);
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDayDate(DateTime.now()), style: Theme.of(context).textTheme.bodyMedium),
                const Text(
                  'Warung Buka',
                  style: TextStyle(color: Colors.green, fontWeight: FontWeight.w600),
                ),
              ],
            ),
            const SizedBox(height: 16),
            summaryAsync.when(
              loading: () => const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Center(child: CircularProgressIndicator()),
              ),
              error: (e, _) => Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: Text('Gagal memuat ringkasan: $e', style: const TextStyle(color: Colors.red)),
              ),
              data: (summary) => Row(
                children: [
                  Expanded(
                    child: _StatCard(
                      label: 'Total Transaksi',
                      value: '${summary.transactionCountToday}',
                      delta: '${summary.transactionDelta >= 0 ? '↑' : '↓'} '
                          '${summary.transactionDelta.abs()} dari kemarin',
                      isUp: summary.transactionDelta >= 0,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _StatCard(
                      label: 'Omzet Hari Ini',
                      value: formatRupiah(summary.revenueToday),
                      delta: summary.revenuePercentDelta == null
                          ? '-'
                          : '${summary.revenuePercentDelta! >= 0 ? '↑' : '↓'} '
                              '${summary.revenuePercentDelta!.abs().toStringAsFixed(0)}% dari kemarin',
                      isUp: (summary.revenuePercentDelta ?? 0) >= 0,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const IncomeTodayScreen()),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text('Sisa Stok Hari Ini', style: Theme.of(context).textTheme.titleMedium),
                    const SizedBox(height: 12),
                    stockAsync.when(
                      loading: () => const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Text('Gagal memuat stok: $e', style: const TextStyle(color: Colors.red)),
                      data: (ingredients) {
                        if (ingredients.isEmpty) {
                          return const Text('Belum ada bahan tercatat.', style: TextStyle(color: Colors.grey));
                        }
                        return GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 3.4,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                          itemCount: ingredients.length,
                          itemBuilder: (context, index) => StockTile(ingredient: ingredients[index]),
                        );
                      },
                    ),
                    const SizedBox(height: 8),
                    Center(
                      child: TextButton(
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => const DailyStockScreen()),
                        ),
                        child: const Text('LIHAT STOK LENGKAP'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.label, required this.value, required this.delta, required this.isUp, this.onTap});

  final String label;
  final String value;
  final String delta;
  final bool isUp;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodyMedium),
                  if (onTap != null) const Icon(Icons.chevron_right, size: 18, color: Colors.grey),
                ],
              ),
              const SizedBox(height: 6),
              Text(value, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
              const SizedBox(height: 4),
              Text(
                delta,
                style: TextStyle(
                  fontSize: 12,
                  color: isUp ? Colors.green : Colors.red,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
