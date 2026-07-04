import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';

import '../../../core/printing/receipt_printer_service.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';
import '../domain/order.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.order});

  final OrderResult order;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _printerService = ReceiptPrinterService();
  bool _isPrinting = false;

  Future<void> _print() async {
    setState(() => _isPrinting = true);
    try {
      if (!await _printerService.isConnected()) {
        final devices = await _printerService.pairedDevices();
        if (!mounted) return;

        final selected = await showDialog<BluetoothDevice>(
          context: context,
          builder: (context) => SimpleDialog(
            title: const Text('Pilih Printer'),
            children: devices.isEmpty
                ? [const Padding(padding: EdgeInsets.all(16), child: Text('Tidak ada printer yang di-pairing.'))]
                : devices
                    .map((d) => SimpleDialogOption(
                          onPressed: () => Navigator.of(context).pop(d),
                          child: Text(d.name ?? d.address ?? '-'),
                        ))
                    .toList(),
          ),
        );

        if (selected == null) return;
        await _printerService.connect(selected);
      }

      await _printerService.printReceipt(widget.order);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Gagal mencetak: $e')));
      }
    } finally {
      if (mounted) setState(() => _isPrinting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final order = widget.order;

    return Scaffold(
      appBar: AppBar(title: const Text('Struk Transaksi')),
      body: Column(
        children: [
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  width: 320,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'Ayam Penyet Cobek Mertua',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 4),
                      Text(order.orderNumber, textAlign: TextAlign.center),
                      Text(formatDateTime(order.createdAt), textAlign: TextAlign.center, style: const TextStyle(fontSize: 12)),
                      const Divider(),
                      for (final item in order.items) ...[
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(child: Text('${item.quantity}x ${item.menuName}')),
                            Text(formatRupiah(item.subtotal)),
                          ],
                        ),
                        for (final v in item.variants)
                          Text('   ${v.variantName}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                        if (item.note != null && item.note!.isNotEmpty)
                          Text('   Catatan: ${item.note}', style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('TOTAL', style: TextStyle(fontWeight: FontWeight.bold)),
                          Text(formatRupiah(order.totalAmount), style: const TextStyle(fontWeight: FontWeight.bold)),
                        ],
                      ),
                      if (order.payment != null) ...[
                        if (order.payment!.receivedAmount != null) ...[
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [const Text('Diterima'), Text(formatRupiah(order.payment!.receivedAmount!))],
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [const Text('Kembali'), Text(formatRupiah(order.payment!.changeAmount ?? 0))],
                          ),
                        ],
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: _isPrinting ? null : _print,
                    icon: const Icon(Icons.print),
                    label: Text(_isPrinting ? 'Mencetak...' : 'Cetak Struk'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Text('Selesai'),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
