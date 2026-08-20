import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../domain/report_models.dart';

typedef ReportPeriodFilter = ({String period, DateTime? date});

/// Resolves the "Hari Ini" / "Bulan Ini" period picker into a concrete date
/// range, mirroring the same boundaries the backend uses for owner-dashboard.
/// When [date] is set, it's used as the anchor day instead of "now" (e.g. a
/// manually picked date from the calendar).
({DateTime from, DateTime to}) rangeForPeriod(String period, [DateTime? date]) {
  final anchor = date ?? DateTime.now();
  if (period == 'month') {
    final from = DateTime(anchor.year, anchor.month, 1);
    final to = DateTime(anchor.year, anchor.month + 1, 0, 23, 59, 59);
    return (from: from, to: to);
  }
  final from = DateTime(anchor.year, anchor.month, anchor.day);
  final to = DateTime(anchor.year, anchor.month, anchor.day, 23, 59, 59);
  return (from: from, to: to);
}

final bestSellersProvider = FutureProvider.autoDispose.family<List<BestSeller>, ReportPeriodFilter>((ref, filter) {
  final range = rangeForPeriod(filter.period, filter.date);
  return ref.watch(reportRepositoryProvider).bestSellers(from: range.from, to: range.to);
});

final channelReportProvider =
    FutureProvider.autoDispose.family<List<ChannelBreakdown>, ReportPeriodFilter>((ref, filter) {
  final range = rangeForPeriod(filter.period, filter.date);
  return ref.watch(reportRepositoryProvider).byChannel(from: range.from, to: range.to);
});

final shiftReportProvider =
    FutureProvider.autoDispose.family<List<ShiftReportEntry>, ReportPeriodFilter>((ref, filter) {
  final range = rangeForPeriod(filter.period, filter.date);
  return ref.watch(reportRepositoryProvider).shifts(from: range.from, to: range.to);
});

final ownerDashboardProvider = FutureProvider.autoDispose.family<OwnerDashboard, ReportPeriodFilter>(
  (ref, filter) => ref.watch(reportRepositoryProvider).ownerDashboard(period: filter.period, date: filter.date),
);
