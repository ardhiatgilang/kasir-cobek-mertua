import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';

final salesReportProvider = FutureProvider.autoDispose((ref) => ref.watch(reportRepositoryProvider).sales());
final bestSellersProvider = FutureProvider.autoDispose((ref) => ref.watch(reportRepositoryProvider).bestSellers());
final channelReportProvider = FutureProvider.autoDispose((ref) => ref.watch(reportRepositoryProvider).byChannel());
final shiftReportProvider = FutureProvider.autoDispose((ref) => ref.watch(reportRepositoryProvider).shifts());

class ReportsScreen extends ConsumerWidget {
  const ReportsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Laporan (Bulan Ini)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _SectionCard(
            title: 'Penjualan Harian',
            child: ref.watch(salesReportProvider).when(
                  loading: () => const _LoadingRow(),
                  error: (e, _) => _ErrorRow(e.toString()),
                  data: (points) => points.isEmpty
                      ? const _EmptyRow()
                      : Column(
                          children: points
                              .map((p) => _KeyValueRow(
                                    p.period,
                                    '${formatRupiah(p.totalRevenue)} (${p.transactionCount}x)',
                                  ))
                              .toList(),
                        ),
                ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Produk Terlaris',
            child: ref.watch(bestSellersProvider).when(
                  loading: () => const _LoadingRow(),
                  error: (e, _) => _ErrorRow(e.toString()),
                  data: (items) => items.isEmpty
                      ? const _EmptyRow()
                      : Column(
                          children: items
                              .map((b) => _KeyValueRow(b.menuName, '${b.totalQuantity} terjual'))
                              .toList(),
                        ),
                ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Per Channel',
            child: ref.watch(channelReportProvider).when(
                  loading: () => const _LoadingRow(),
                  error: (e, _) => _ErrorRow(e.toString()),
                  data: (items) => items.isEmpty
                      ? const _EmptyRow()
                      : Column(
                          children: items
                              .map((c) => _KeyValueRow(_channelLabel(c.channel), formatRupiah(c.totalRevenue)))
                              .toList(),
                        ),
                ),
          ),
          const SizedBox(height: 16),
          _SectionCard(
            title: 'Riwayat Shift Kasir',
            child: ref.watch(shiftReportProvider).when(
                  loading: () => const _LoadingRow(),
                  error: (e, _) => _ErrorRow(e.toString()),
                  data: (shifts) => shifts.isEmpty
                      ? const _EmptyRow()
                      : Column(
                          children: shifts
                              .map((s) => _KeyValueRow(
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

  String _channelLabel(String channel) => switch (channel) {
        'dine_in' => 'Dine-in',
        'takeaway' => 'Takeaway',
        'online' => 'Online',
        _ => channel,
      };
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.child});
  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            child,
          ],
        ),
      ),
    );
  }
}

class _KeyValueRow extends StatelessWidget {
  const _KeyValueRow(this.left, this.right);
  final String left;
  final String right;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(child: Text(left)),
          Text(right, style: const TextStyle(fontWeight: FontWeight.w600)),
        ],
      ),
    );
  }
}

class _LoadingRow extends StatelessWidget {
  const _LoadingRow();
  @override
  Widget build(BuildContext context) => const Padding(
        padding: EdgeInsets.symmetric(vertical: 8),
        child: LinearProgressIndicator(),
      );
}

class _ErrorRow extends StatelessWidget {
  const _ErrorRow(this.message);
  final String message;
  @override
  Widget build(BuildContext context) => Text(message, style: const TextStyle(color: Colors.red));
}

class _EmptyRow extends StatelessWidget {
  const _EmptyRow();
  @override
  Widget build(BuildContext context) => const Text('Belum ada data.', style: TextStyle(color: Colors.grey));
}
