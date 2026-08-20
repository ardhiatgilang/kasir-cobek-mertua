import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../ingredients/presentation/ingredients_screen.dart';
import '../../ingredients/presentation/stock_tile.dart';
import '../../order_history/presentation/order_history_screen.dart';
import 'income_screen.dart';
import 'report_providers.dart';
import 'report_widgets.dart';
import 'sales_trend_chart.dart';

final ownerDashboardPeriodProvider =
    StateProvider.autoDispose<ReportPeriodFilter>((ref) => (period: 'today', date: null));

final _ownerStockProvider = FutureProvider.autoDispose((ref) => ref.watch(ingredientRepositoryProvider).list());

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(ownerDashboardPeriodProvider);
    final dashboardAsync = ref.watch(ownerDashboardProvider(filter));
    final stockAsync = ref.watch(_ownerStockProvider);

    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(ownerDashboardProvider);
          ref.invalidate(_ownerStockProvider);
        },
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            _DashboardHeader(
              filter: filter,
              onFilterChanged: (f) => ref.read(ownerDashboardPeriodProvider.notifier).state = f,
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: dashboardAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.symmetric(vertical: 24),
                  child: Center(child: CircularProgressIndicator()),
                ),
                error: (e, _) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  child: Text('Gagal memuat ringkasan: $e', style: const TextStyle(color: Colors.red)),
                ),
                data: (d) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            label: 'Total Omzet',
                            value: formatRupiah(d.totalRevenue),
                            delta: d.revenueDeltaPercent == null
                                ? '-'
                                : '${d.revenueDeltaPercent! >= 0 ? '↑' : '↓'} '
                                    '${d.revenueDeltaPercent!.abs().toStringAsFixed(0)}% ${d.deltaLabel}',
                            isUp: (d.revenueDeltaPercent ?? 0) >= 0,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const IncomeScreen()),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Total Transaksi',
                            value: '${d.totalTransactions}',
                            delta: '${d.transactionDelta >= 0 ? '↑' : '↓'} '
                                '${d.transactionDelta.abs()} ${d.deltaLabel}',
                            isUp: d.transactionDelta >= 0,
                            onTap: () => Navigator.of(context).push(
                              MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: StatTile(
                            label: 'Total Porsi Terjual',
                            value: '${d.totalItemsSold}',
                            delta: '${d.itemsDelta >= 0 ? '↑' : '↓'} '
                                '${d.itemsDelta.abs()} ${d.deltaLabel}',
                            isUp: d.itemsDelta >= 0,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: StatTile(
                            label: 'Rata-rata / Transaksi',
                            value: formatRupiah(d.avgPerTransaction),
                            delta: null,
                            isUp: true,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SectionCard(
                      title: 'Grafik Penjualan',
                      child: SalesTrendChart(points: d.chart, isCurved: true),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Card(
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
                            MaterialPageRoute(builder: (_) => const IngredientsScreen()),
                          ),
                          child: const Text('KELOLA BAHAN'),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardHeader extends StatelessWidget {
  const _DashboardHeader({required this.filter, required this.onFilterChanged});

  final ReportPeriodFilter filter;
  final ValueChanged<ReportPeriodFilter> onFilterChanged;

  Future<void> _handleSelected(BuildContext context, String value) async {
    if (value == 'custom') {
      final picked = await showDatePicker(
        context: context,
        initialDate: filter.date ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (picked == null) return;
      onFilterChanged((period: 'today', date: picked));
      return;
    }
    onFilterChanged((period: value, date: null));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Theme.of(context).colorScheme.primary,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Dashboard',
                    style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.notifications_none, color: Colors.white),
                    onPressed: () {},
                  ),
                ],
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      formatDayDate(DateTime.now()),
                      style: const TextStyle(color: Colors.white70),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  PopupMenuButton<String>(
                    onSelected: (v) => _handleSelected(context, v),
                    itemBuilder: (context) => const [
                      PopupMenuItem(value: 'today', child: Text('Hari Ini')),
                      PopupMenuItem(value: 'month', child: Text('Bulan Ini')),
                      PopupMenuItem(
                        value: 'custom',
                        child: Row(
                          children: [
                            Icon(Icons.calendar_month_outlined, size: 18),
                            SizedBox(width: 8),
                            Text('Pilih Tanggal...'),
                          ],
                        ),
                      ),
                    ],
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          filter.date != null
                              ? formatDate(filter.date!)
                              : (filter.period == 'today' ? 'Hari Ini' : 'Bulan Ini'),
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                        ),
                        const Icon(Icons.keyboard_arrow_down, color: Colors.white, size: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
