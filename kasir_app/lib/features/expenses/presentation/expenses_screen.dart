import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../../core/utils/excel_export.dart';
import '../../reports/domain/report_models.dart';
import '../../reports/presentation/period_filter.dart';
import '../domain/expense.dart';
import 'expense_form_dialog.dart';

final expensesProvider = FutureProvider.autoDispose.family<List<Expense>, ({PeriodPreset preset, DateTime? customDate})>(
  (ref, filter) {
    final range = rangeForPreset(filter.preset, filter.customDate);
    return ref.watch(expenseRepositoryProvider).list(dateFrom: range.from, dateTo: range.to);
  },
);

class ExpensesScreen extends ConsumerStatefulWidget {
  const ExpensesScreen({super.key});

  @override
  ConsumerState<ExpensesScreen> createState() => _ExpensesScreenState();
}

class _ExpensesScreenState extends ConsumerState<ExpensesScreen> {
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

  Future<void> _addExpense(BuildContext context, WidgetRef ref) async {
    final result = await showExpenseFormDialog(context);
    if (result == null) return;

    try {
      await ref.read(expenseRepositoryProvider).create(
            description: result.description,
            amount: result.amount,
            expenseDate: result.expenseDate,
          );
      ref.invalidate(expensesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _deleteExpense(BuildContext context, WidgetRef ref, int id) async {
    try {
      await ref.read(expenseRepositoryProvider).delete(id);
      ref.invalidate(expensesProvider);
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final filterKey = (preset: _preset, customDate: _customDate);
    final expensesAsync = ref.watch(expensesProvider(filterKey));
    final periodLabel = periodPresetLabel(_preset, _customDate);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pengeluaran'),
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
            child: expensesAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat pengeluaran: $e')),
              data: (expenses) {
                final total = expenses.fold<double>(0, (sum, e) => sum + e.amount);

                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(expensesProvider),
                  child: Column(
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        color: Theme.of(context).colorScheme.primaryContainer,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Total Pengeluaran ($periodLabel)', style: Theme.of(context).textTheme.bodyMedium),
                            Text(
                              formatRupiah(total),
                              style:
                                  Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      Expanded(
                        child: expenses.isEmpty
                            ? const Center(child: Text('Belum ada pengeluaran tercatat.'))
                            : ListView.separated(
                                itemCount: expenses.length,
                                separatorBuilder: (_, _) => const Divider(height: 1),
                                itemBuilder: (context, index) {
                                  final expense = expenses[index];
                                  return ListTile(
                                    title: Text(expense.description),
                                    subtitle: Text(
                                      '${formatDate(expense.expenseDate)}'
                                      '${expense.recordedBy != null ? ' • ${expense.recordedBy}' : ''}',
                                    ),
                                    trailing: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text(
                                          formatRupiah(expense.amount),
                                          style: const TextStyle(fontWeight: FontWeight.bold),
                                        ),
                                        IconButton(
                                          icon: const Icon(Icons.delete_outline, color: Colors.red),
                                          onPressed: () => _deleteExpense(context, ref, expense.id),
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
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addExpense(context, ref),
        icon: const Icon(Icons.add),
        label: const Text('Catat Pengeluaran'),
      ),
    );
  }
}
