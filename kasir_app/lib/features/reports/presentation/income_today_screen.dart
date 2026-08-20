import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/channel_labels.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/excel_export.dart';
import '../../order_history/presentation/order_detail_screen.dart';
import '../../pos/domain/order.dart';

final _todayIncomeOrdersProvider = FutureProvider.autoDispose((ref) {
  final now = DateTime.now();
  return ref.watch(orderRepositoryProvider).history(dateFrom: DateTime(now.year, now.month, now.day));
});

/// Read-only "Pemasukan Hari Ini" view for the kasir role — scoped to today
/// only (no period filter), unlike the owner's full [IncomeScreen].
class IncomeTodayScreen extends ConsumerStatefulWidget {
  const IncomeTodayScreen({super.key});

  @override
  ConsumerState<IncomeTodayScreen> createState() => _IncomeTodayScreenState();
}

class _IncomeTodayScreenState extends ConsumerState<IncomeTodayScreen> {
  bool _isExporting = false;

  Future<void> _handleExportAction(String action, List<OrderResult> orders) async {
    const periodLabel = 'Hari Ini';

    setState(() => _isExporting = true);
    try {
      if (action == 'save') {
        final saved = await saveIncomeReportToDevice(periodLabel: periodLabel, orders: orders);
        if (saved && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan berhasil disimpan.')));
        }
      } else {
        await shareIncomeReport(periodLabel: periodLabel, orders: orders);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mengekspor: $e')));
      }
    } finally {
      if (mounted) setState(() => _isExporting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(_todayIncomeOrdersProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemasukan Hari Ini'),
        actions: [
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            )
          else
            ordersAsync.maybeWhen(
              data: (orders) => PopupMenuButton<String>(
                icon: const Icon(Icons.ios_share),
                tooltip: 'Export ke Excel',
                onSelected: (action) => _handleExportAction(action, orders),
                itemBuilder: (context) => const [
                  PopupMenuItem(
                    value: 'save',
                    child: Row(
                      children: [
                        Icon(Icons.save_alt, size: 18),
                        SizedBox(width: 8),
                        Text('Simpan ke Perangkat'),
                      ],
                    ),
                  ),
                  PopupMenuItem(
                    value: 'share',
                    child: Row(
                      children: [
                        Icon(Icons.share_outlined, size: 18),
                        SizedBox(width: 8),
                        Text('Bagikan'),
                      ],
                    ),
                  ),
                ],
              ),
              orElse: () => const SizedBox.shrink(),
            ),
        ],
      ),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat pemasukan: $e')),
        data: (orders) {
          final paidOrders = orders.where((o) => o.status != 'void').toList();
          final total = paidOrders.fold<double>(0, (sum, o) => sum + o.totalAmount);

          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(_todayIncomeOrdersProvider),
            child: Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Total Pemasukan (Hari Ini)', style: Theme.of(context).textTheme.bodyMedium),
                      Text(
                        formatRupiah(total),
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 2),
                      Text('${paidOrders.length} transaksi', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
                Expanded(
                  child: orders.isEmpty
                      ? const Center(child: Text('Belum ada pemasukan hari ini.'))
                      : ListView.separated(
                          itemCount: orders.length,
                          separatorBuilder: (_, _) => const Divider(height: 1),
                          itemBuilder: (context, index) {
                            final order = orders[index];
                            final isVoid = order.status == 'void';
                            return ListTile(
                              title: Text(order.orderNumber),
                              subtitle: Text('${channelLabel(order.channel)} • ${formatDateTime(order.createdAt)}'),
                              trailing: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    formatRupiah(order.totalAmount),
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      decoration: isVoid ? TextDecoration.lineThrough : null,
                                    ),
                                  ),
                                  if (isVoid)
                                    const Text('Dibatalkan', style: TextStyle(fontSize: 11, color: Colors.red)),
                                ],
                              ),
                              onTap: () => Navigator.of(context).push(
                                MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
