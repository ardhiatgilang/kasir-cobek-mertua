import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../order_history/presentation/order_history_screen.dart';
import 'channel_breakdown_chart.dart';
import 'income_screen.dart';
import 'report_providers.dart';
import 'report_widgets.dart';

final _laporanPeriodProvider =
    StateProvider.autoDispose<ReportPeriodFilter>((ref) => (period: 'today', date: null));

class LaporanScreen extends ConsumerWidget {
  const LaporanScreen({super.key});

  Future<void> _handleSelected(BuildContext context, WidgetRef ref, ReportPeriodFilter current, String value) async {
    if (value == 'custom') {
      final picked = await showDatePicker(
        context: context,
        initialDate: current.date ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (picked == null) return;
      ref.read(_laporanPeriodProvider.notifier).state = (period: 'today', date: picked);
      return;
    }
    ref.read(_laporanPeriodProvider.notifier).state = (period: value, date: null);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final filter = ref.watch(_laporanPeriodProvider);
    final periodLabel =
        filter.date != null ? formatDate(filter.date!) : (filter.period == 'today' ? 'Hari Ini' : 'Bulan Ini');

    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Laporan'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Ringkasan'),
              Tab(text: 'Menu Terlaris'),
              Tab(text: 'Performa Channel'),
            ],
          ),
        ),
        body: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
              child: Row(
                children: [
                  const Text('Periode', style: TextStyle(fontWeight: FontWeight.w600)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: PopupMenuButton<String>(
                      onSelected: (v) => _handleSelected(context, ref, filter, v),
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
                      child: InputDecorator(
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(borderRadius: BorderRadius.all(Radius.circular(24))),
                          contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(periodLabel),
                            const Icon(Icons.keyboard_arrow_down, size: 18),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _RingkasanTab(filter: filter),
                  _MenuTerlarisTab(filter: filter),
                  _PerformaChannelTab(filter: filter),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RingkasanTab extends ConsumerWidget {
  const _RingkasanTab({required this.filter});
  final ReportPeriodFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(ownerDashboardProvider(filter));
    final shiftsAsync = ref.watch(shiftReportProvider(filter));

    return RefreshIndicator(
      onRefresh: () async {
        ref.invalidate(ownerDashboardProvider);
        ref.invalidate(shiftReportProvider);
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          dashboardAsync.when(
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
              ],
            ),
          ),
          const SizedBox(height: 16),
          SectionCard(
            title: 'Riwayat Shift Kasir',
            child: shiftsAsync.when(
              loading: () => const LoadingRow(),
              error: (e, _) => ErrorRow(e.toString()),
              data: (shifts) => shifts.isEmpty
                  ? const EmptyRow()
                  : Column(
                      children: shifts
                          .map((s) => KeyValueRow(
                                '${s.cashierName} • ${formatDateTime(s.openedAt)}',
                                s.status == 'open'
                                    ? 'Sedang berjalan'
                                    : 'Selisih ${formatRupiah(s.closingDifference ?? 0)}',
                              ))
                          .toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _MenuTerlarisTab extends ConsumerWidget {
  const _MenuTerlarisTab({required this.filter});
  final ReportPeriodFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bestSellersAsync = ref.watch(bestSellersProvider(filter));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(bestSellersProvider),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Produk Terlaris',
            child: bestSellersAsync.when(
              loading: () => const LoadingRow(),
              error: (e, _) => ErrorRow(e.toString()),
              data: (items) => items.isEmpty
                  ? const EmptyRow()
                  : Column(
                      children:
                          items.map((b) => KeyValueRow(b.menuName, '${b.totalQuantity} terjual')).toList(),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PerformaChannelTab extends ConsumerWidget {
  const _PerformaChannelTab({required this.filter});
  final ReportPeriodFilter filter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final channelAsync = ref.watch(channelReportProvider(filter));

    return RefreshIndicator(
      onRefresh: () async => ref.invalidate(channelReportProvider),
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SectionCard(
            title: 'Omzet Berdasarkan Sumber Order',
            child: channelAsync.when(
              loading: () => const LoadingRow(),
              error: (e, _) => ErrorRow(e.toString()),
              data: (items) => items.isEmpty ? const EmptyRow() : ChannelBreakdownChart(items: items),
            ),
          ),
        ],
      ),
    );
  }
}
