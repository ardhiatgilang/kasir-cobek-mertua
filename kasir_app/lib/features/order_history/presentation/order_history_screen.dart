import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/channel_labels.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../pos/domain/order.dart';
import 'order_detail_screen.dart';
import 'void_order_dialog.dart';

enum _DatePreset { all, today, last7, last30, custom }

class _OrderHistoryFilter {
  const _OrderHistoryFilter({this.channel, this.status, this.datePreset = _DatePreset.all, this.customDate});

  final String? channel;
  final String? status;
  final _DatePreset datePreset;
  final DateTime? customDate;

  DateTime? get dateFrom {
    final now = DateTime.now();
    return switch (datePreset) {
      _DatePreset.all => null,
      _DatePreset.today => DateTime(now.year, now.month, now.day),
      _DatePreset.last7 => now.subtract(const Duration(days: 6)),
      _DatePreset.last30 => now.subtract(const Duration(days: 29)),
      _DatePreset.custom => customDate,
    };
  }

  DateTime? get dateTo => datePreset == _DatePreset.custom ? customDate : null;

  _OrderHistoryFilter copyWith({
    String? channel,
    bool clearChannel = false,
    String? status,
    bool clearStatus = false,
    _DatePreset? datePreset,
    DateTime? customDate,
  }) {
    return _OrderHistoryFilter(
      channel: clearChannel ? null : (channel ?? this.channel),
      status: clearStatus ? null : (status ?? this.status),
      datePreset: datePreset ?? this.datePreset,
      customDate: datePreset == _DatePreset.custom ? (customDate ?? this.customDate) : null,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is _OrderHistoryFilter &&
      other.channel == channel &&
      other.status == status &&
      other.datePreset == datePreset &&
      other.customDate == customDate;

  @override
  int get hashCode => Object.hash(channel, status, datePreset, customDate);
}

final orderHistoryProvider = FutureProvider.autoDispose.family<List<OrderResult>, _OrderHistoryFilter>(
  (ref, filter) => ref.watch(orderRepositoryProvider).history(
        channel: filter.channel,
        status: filter.status,
        dateFrom: filter.dateFrom,
        dateTo: filter.dateTo,
      ),
);

const List<(String label, _DatePreset value)> _datePresetOptions = [
  ('Semua Tanggal', _DatePreset.all),
  ('Hari Ini', _DatePreset.today),
  ('7 Hari Terakhir', _DatePreset.last7),
  ('30 Hari Terakhir', _DatePreset.last30),
];

const List<(String label, String? value)> _statusOptions = [
  ('Semua Status', null),
  ('Lunas', 'paid'),
  ('Dibatalkan', 'void'),
];

class OrderHistoryScreen extends ConsumerStatefulWidget {
  const OrderHistoryScreen({super.key, this.initialDate});

  /// When set, the screen opens pre-filtered to this single day (e.g. drilling
  /// in from a daily income row) instead of showing all transactions.
  final DateTime? initialDate;

  @override
  ConsumerState<OrderHistoryScreen> createState() => _OrderHistoryScreenState();
}

class _OrderHistoryScreenState extends ConsumerState<OrderHistoryScreen> {
  late _OrderHistoryFilter _filter = widget.initialDate == null
      ? const _OrderHistoryFilter()
      : _OrderHistoryFilter(datePreset: _DatePreset.custom, customDate: widget.initialDate);
  final _searchController = TextEditingController();
  String _search = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _confirmVoid(BuildContext context, WidgetRef ref, int orderId, String orderNumber) async {
    final reason = await showVoidOrderDialog(context, orderNumber);
    if (reason == null) return;

    try {
      await ref.read(orderRepositoryProvider).voidOrder(orderId, reason);
      ref.invalidate(orderHistoryProvider);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('$orderNumber berhasil dibatalkan.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    }
  }

  Future<void> _pickChannel() async {
    final result = await _showPicker<String?>(
      title: 'Filter Sumber Order',
      options: [
        ('Semua Channel', null),
        for (final c in kAllChannels) (c.$2, c.$1),
      ],
      current: _filter.channel,
    );
    if (result == null) return; // dismissed without choosing — keep current filter
    setState(() => _filter = _filter.copyWith(channel: result.value, clearChannel: result.value == null));
  }

  Future<void> _pickStatus() async {
    final result = await _showPicker<String?>(
      title: 'Filter Status',
      options: _statusOptions,
      current: _filter.status,
    );
    if (result == null) return;
    setState(() => _filter = _filter.copyWith(status: result.value, clearStatus: result.value == null));
  }

  Future<void> _pickDate() async {
    final result = await showModalBottomSheet<({_DatePreset value})>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text('Filter Tanggal', style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final option in _datePresetOptions)
              RadioListTile<_DatePreset>(
                title: Text(option.$1),
                value: option.$2,
                groupValue: _filter.datePreset,
                onChanged: (v) => Navigator.of(context).pop((value: v as _DatePreset)),
              ),
            ListTile(
              leading: const Icon(Icons.calendar_month_outlined),
              title: Text(
                _filter.datePreset == _DatePreset.custom && _filter.customDate != null
                    ? 'Tanggal: ${formatDate(_filter.customDate!)}'
                    : 'Pilih Tanggal...',
              ),
              onTap: () => Navigator.of(context).pop((value: _DatePreset.custom)),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
    if (result == null) return;

    if (result.value == _DatePreset.custom) {
      if (!mounted) return;
      final picked = await showDatePicker(
        context: context,
        initialDate: _filter.customDate ?? DateTime.now(),
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );
      if (picked == null) return;
      setState(() => _filter = _filter.copyWith(datePreset: _DatePreset.custom, customDate: picked));
      return;
    }

    setState(() => _filter = _filter.copyWith(datePreset: result.value));
  }

  /// Returns `null` when the sheet is dismissed without a choice, or a
  /// `(value: T)` record when an option was picked — including when that
  /// option's own value is `null` (e.g. "Semua Channel"), which would
  /// otherwise be indistinguishable from "dismissed".
  Future<({T value})?> _showPicker<T>({
    required String title,
    required List<(String label, T value)> options,
    required T current,
  }) {
    return showModalBottomSheet<({T value})>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(title, style: Theme.of(context).textTheme.titleMedium),
            ),
            for (final option in options)
              RadioListTile<T>(
                title: Text(option.$1),
                value: option.$2,
                groupValue: current,
                onChanged: (v) => Navigator.of(context).pop((value: v as T)),
              ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordersAsync = ref.watch(orderHistoryProvider(_filter));
    final authState = ref.watch(authControllerProvider);
    final isOwner = authState is AuthAuthenticated && authState.user.isOwner;
    final hasActiveFilter = _filter.channel != null || _filter.status != null || _filter.datePreset != _DatePreset.all;

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Cari no. transaksi...',
                prefixIcon: const Icon(Icons.search),
                isDense: true,
                suffixIcon: _search.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _search = '');
                        },
                      ),
              ),
              onChanged: (v) => setState(() => _search = v.trim().toLowerCase()),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                _FilterChoiceChip(
                  label: _filter.datePreset == _DatePreset.custom
                      ? (_filter.customDate == null ? 'Pilih Tanggal' : formatDate(_filter.customDate!))
                      : _datePresetOptions.firstWhere((o) => o.$2 == _filter.datePreset).$1,
                  selected: _filter.datePreset != _DatePreset.all,
                  onSelected: (_) => _pickDate(),
                ),
                const SizedBox(width: 8),
                _FilterChoiceChip(
                  label: _filter.channel == null ? 'Semua Channel' : channelLabel(_filter.channel!),
                  selected: _filter.channel != null,
                  onSelected: (_) => _pickChannel(),
                ),
                const SizedBox(width: 8),
                _FilterChoiceChip(
                  label: _statusOptions.firstWhere((o) => o.$2 == _filter.status).$1,
                  selected: _filter.status != null,
                  onSelected: (_) => _pickStatus(),
                ),
                if (hasActiveFilter) ...[
                  const SizedBox(width: 8),
                  ActionChip(
                    avatar: const Icon(Icons.clear, size: 16),
                    label: const Text('Reset', style: TextStyle(color: Colors.black87)),
                    onPressed: () => setState(() => _filter = const _OrderHistoryFilter()),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: 4),
          Expanded(
            child: ordersAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat riwayat: $e')),
              data: (orders) {
                final filtered = _search.isEmpty
                    ? orders
                    : orders.where((o) => o.orderNumber.toLowerCase().contains(_search)).toList();

                if (filtered.isEmpty) {
                  return Center(
                    child: Text(orders.isEmpty ? 'Belum ada transaksi.' : 'Tidak ada transaksi yang cocok.'),
                  );
                }
                return RefreshIndicator(
                  onRefresh: () async => ref.invalidate(orderHistoryProvider),
                  child: ListView.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const Divider(height: 1),
                    itemBuilder: (context, index) {
                      final order = filtered[index];
                      final isVoid = order.status == 'void';
                      final canVoid = isOwner && !isVoid;

                      return ListTile(
                        title: Text(order.orderNumber),
                        subtitle: Text(
                          kPlatformSettledChannels.contains(order.channel)
                              ? '${channelLabel(order.channel)} • Sudah Dibayar (Online) • ${formatDateTime(order.createdAt)}'
                              : '${channelLabel(order.channel)} • ${formatDateTime(order.createdAt)}',
                        ),
                        onTap: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => OrderDetailScreen(order: order)),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Column(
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
                            if (canVoid)
                              IconButton(
                                icon: const Icon(Icons.cancel_outlined, color: Colors.red),
                                tooltip: 'Batalkan transaksi',
                                onPressed: () => _confirmVoid(context, ref, order.id, order.orderNumber),
                              ),
                          ],
                        ),
                      );
                    },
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

/// A ChoiceChip with an explicit label color per state — the app's default
/// chip theme resolves unselected labels to a near-invisible light gray.
class _FilterChoiceChip extends StatelessWidget {
  const _FilterChoiceChip({required this.label, required this.selected, required this.onSelected});

  final String label;
  final bool selected;
  final ValueChanged<bool> onSelected;

  @override
  Widget build(BuildContext context) {
    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(color: selected ? Colors.white : Colors.black87),
      ),
      selected: selected,
      onSelected: onSelected,
    );
  }
}

