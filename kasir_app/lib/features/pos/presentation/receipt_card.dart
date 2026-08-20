import 'package:flutter/material.dart';

import '../../../core/utils/channel_labels.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/order.dart';
import '../domain/receipt_fields.dart';

String paymentMethodLabel(String method) => switch (method) {
      'cash' => 'Tunai',
      'qris' => 'QRIS',
      'digital_wallet' => 'E-Wallet',
      _ => method,
    };

/// The struk/receipt content shared by the post-checkout Pembayaran screen
/// and the Riwayat Transaksi detail view, so both stay visually identical.
class ReceiptCard extends StatelessWidget {
  const ReceiptCard({super.key, required this.order});

  final OrderResult order;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isVoid = order.status == 'void';
    final isPlatformSettled = kPlatformSettledChannels.contains(order.channel);
    final statusLabel = isPlatformSettled
        ? 'Sudah Dibayar (Online)'
        : order.payment != null
            ? 'Lunas (${paymentMethodLabel(order.payment!.method)})'
            : 'Lunas';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (isVoid) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Transaksi Dibatalkan',
                      style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    if (order.voidReason != null && order.voidReason!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text('Alasan: ${order.voidReason}', style: const TextStyle(color: Colors.red)),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
            ],
            Text(
              receiptTitle(order.channel),
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(channelIcon(order.channel), color: scheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        channelLabel(order.channel),
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      Text(order.orderNumber, style: const TextStyle(fontSize: 12, color: Colors.grey)),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Text(
              'Total Pembayaran',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            Text(
              formatRupiah(order.totalAmount),
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    decoration: isVoid ? TextDecoration.lineThrough : null,
                  ),
            ),
            const SizedBox(height: 16),
            Text('Status Pembayaran', style: Theme.of(context).textTheme.bodyMedium),
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.green.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel,
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
            const Divider(),
            _InfoRow('Tanggal', formatDate(order.createdAt)),
            _InfoRow('Waktu', formatTime(order.createdAt)),
            _InfoRow('Kasir', order.cashierName),
            for (final field in receiptExtraFields(order)) _InfoRow(field.$1, field.$2),
            const Divider(),
            Text('Rincian Pesanan', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            for (final item in order.items) ...[
              Row(
                children: [
                  SizedBox(width: 24, child: Text('${item.quantity}')),
                  Expanded(child: Text(item.menuName)),
                  SizedBox(width: 72, child: Text(formatRupiah(item.unitPrice), textAlign: TextAlign.right)),
                  SizedBox(width: 80, child: Text(formatRupiah(item.subtotal), textAlign: TextAlign.right)),
                ],
              ),
              for (final v in item.variants)
                Text('   ${v.variantName}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
              if (item.note != null && item.note!.isNotEmpty)
                Text('   Catatan: ${item.note}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
            const Divider(),
            _InfoRow('Subtotal', formatRupiah(order.totalAmount)),
            _InfoRow('TOTAL', formatRupiah(order.totalAmount)),
          ],
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow(this.label, this.value);
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }
}
