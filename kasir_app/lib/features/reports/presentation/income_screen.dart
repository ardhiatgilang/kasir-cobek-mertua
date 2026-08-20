import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/excel_export.dart';
import '../../expenses/domain/expense.dart';
import '../../order_history/presentation/order_history_screen.dart';
import '../domain/report_models.dart';
import 'period_filter.dart';

final dailyIncomeProvider = FutureProvider.autoDispose.family<List<SalesPoint>, ({PeriodPreset preset, DateTime? customDate})>(
  (ref, filter) {
    final range = rangeForPreset(filter.preset, filter.customDate);
    return ref.watch(reportRepositoryProvider).sales(from: range.from, to: range.to);
  },
);

class IncomeScreen extends ConsumerStatefulWidget {
  const IncomeScreen({super.key});

  @override
  ConsumerState<IncomeScreen> createState() => _IncomeScreenState();
}

class _IncomeScreenState extends ConsumerState<IncomeScreen> {
  PeriodPreset _preset = PeriodPreset.month;
  DateTime? _customDate;
  bool _isExporting = false;

  Future<({List<BestSeller> income, List<Expense> expenses})> _fetchReportData() async {
    final range = rangeForPreset(_preset, _customDate);
    final income = await ref.read(reportRepositoryProvider).bestSellers(from: range.from, to: range.to, limit: 100);
    final expenses = await ref.read(expenseRepositoryProvider).list(dateFrom: range.from, dateTo: range.to);
    return (income: income, expenses: expenses);
  }

  Future<void> _handleExportAction(String action) async {
    final periodLabel = periodPresetLabel(_preset, _customDate);

    setState(() => _isExporting = true);
    try {
      final data = await _fetchReportData();
      if (action == 'save') {
        final saved = await saveIncomeExpenseReportToDevice(
          periodLabel: periodLabel,
          income: data.income,
          expenses: data.expenses,
        );
        if (saved && mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Laporan berhasil disimpan.')));
        }
      } else {
        await shareIncomeExpenseReport(periodLabel: periodLabel, income: data.income, expenses: data.expenses);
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
    final filterKey = (preset: _preset, customDate: _customDate);
    final incomeAsync = ref.watch(dailyIncomeProvider(filterKey));
    final periodLabel = periodPresetLabel(_preset, _customDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pemasukan'),
        actions: [
          if (_isExporting)
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Center(
                child: SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2)),
              ),
            )
          else
            PopupMenuButton<String>(
              icon: const Icon(Icons.ios_share),
              tooltip: 'Export ke Excel',
              onSelected: _handleExportAction,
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
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
            child: PeriodFilterField(
              preset: _preset,
              customDate: _customDate,
              onChanged: (preset, customDate) => setState(() {
                _preset = preset;
                _customDate = customDate;
              }),
            ),
          ),
          const SizedBox(height: 12),
          Expanded(
            child: incomeAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat pemasukan: $e')),
              data: (points) {
                final total = points.fold<double>(0, (sum, p) => sum + p.totalRevenue);
                final days = points.reversed.toList(); // most recent day first

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(dailyIncomeProvider),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Pemasukan ($periodLabel)', style: Theme.of(context).textTheme.bodyMedium),
                            Text(
                              formatRupiah(total),
                              style:
                                  Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: days.isEmpty
                            ? const Center(child: Text('Belum ada pemasukan tercatat.'))
                            : ListView.separated(
                                itemCount: days.length,
                                separatorBuilder: (_, _) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final day = days[index];
                                  final date = DateTime.parse(day.period);
                                  return ListTile(
                                    title: Text(formatDayDate(date)),
                                    subtitle: Text('${day.transactionCount} transaksi'),
                                    trailing: Text(
                                      formatRupiah(day.totalRevenue),
                                      style: const TextStyle(fontWeight: FontWeight.bold),
                                    ),
                                    onTap: () => Navigator.of(context).push(
                                      MaterialPageRoute(builder: (_) => OrderHistoryScreen(initialDate: date)),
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
          ),
        ],
      ),
    );
  }
}
