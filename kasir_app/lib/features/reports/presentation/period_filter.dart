import 'package:flutter/material.dart';

import '../../../core/utils/date_formatter.dart';

enum PeriodPreset { month, lastMonth, last7, last30, custom }

const List<(String label, PeriodPreset value)> periodPresetOptions = [
  ('Bulan Ini', PeriodPreset.month),
  ('Bulan Lalu', PeriodPreset.lastMonth),
  ('7 Hari Terakhir', PeriodPreset.last7),
  ('30 Hari Terakhir', PeriodPreset.last30),
];

({DateTime from, DateTime to}) rangeForPreset(PeriodPreset preset, DateTime? customDate) {
  final now = DateTime.now();
  switch (preset) {
    case PeriodPreset.month:
      return (from: DateTime(now.year, now.month, 1), to: DateTime(now.year, now.month + 1, 0, 23, 59, 59));
    case PeriodPreset.lastMonth:
      final lastMonth = DateTime(now.year, now.month - 1, 1);
      return (from: lastMonth, to: DateTime(lastMonth.year, lastMonth.month + 1, 0, 23, 59, 59));
    case PeriodPreset.last7:
      return (from: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 6)), to: now);
    case PeriodPreset.last30:
      return (from: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 29)), to: now);
    case PeriodPreset.custom:
      final d = customDate ?? now;
      return (from: DateTime(d.year, d.month, d.day), to: DateTime(d.year, d.month, d.day, 23, 59, 59));
  }
}

String periodPresetLabel(PeriodPreset preset, DateTime? customDate) {
  if (preset == PeriodPreset.custom) {
    return customDate == null ? 'Pilih Tanggal' : formatDate(customDate);
  }
  return periodPresetOptions.firstWhere((o) => o.$2 == preset).$1;
}

/// A "Periode" labeled dropdown field — used by Pemasukan and Pengeluaran to
/// pick a date range (or a single custom day) for filtering their lists.
class PeriodFilterField extends StatelessWidget {
  const PeriodFilterField({
    super.key,
    required this.preset,
    required this.customDate,
    required this.onChanged,
  });

  final PeriodPreset preset;
  final DateTime? customDate;
  final void Function(PeriodPreset preset, DateTime? customDate) onChanged;

  Future<void> _handleSelected(BuildContext context, PeriodPreset value) async {
    if (value == PeriodPreset.custom) {
      final picked = await showDatePicker(
        context: context,
        initialDate: customDate ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (picked == null) return;
      onChanged(PeriodPreset.custom, picked);
      return;
    }
    onChanged(value, null);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        const Text('Periode', style: TextStyle(fontWeight: FontWeight.w600)),
        const SizedBox(width: 12),
        Expanded(
          child: PopupMenuButton<PeriodPreset>(
            onSelected: (v) => _handleSelected(context, v),
            itemBuilder: (context) => [
              for (final option in periodPresetOptions) PopupMenuItem(value: option.$2, child: Text(option.$1)),
              const PopupMenuItem(
                value: PeriodPreset.custom,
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
                  Text(periodPresetLabel(preset, customDate)),
                  const Icon(Icons.keyboard_arrow_down, size: 18),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}
