import 'package:flutter/material.dart';

import '../../../core/printing/printer_picker_dialog.dart';
import '../../../core/printing/receipt_printer_service.dart';
import '../../../core/storage/printer_prefs_storage.dart';
import '../domain/order.dart';
import 'receipt_card.dart';

class ReceiptScreen extends StatefulWidget {
  const ReceiptScreen({super.key, required this.order});

  final OrderResult order;

  @override
  State<ReceiptScreen> createState() => _ReceiptScreenState();
}

class _ReceiptScreenState extends State<ReceiptScreen> {
  final _printerService = ReceiptPrinterService();
  final _printerPrefs = PrinterPrefsStorage();
  bool _isPrinting = false;

  Future<void> _print() async {
    setState(() => _isPrinting = true);
    try {
      if (!await _printerService.isConnected()) {
        final saved = await _printerPrefs.read();
        var connected = false;

        if (saved != null) {
          final devices = await _printerService.pairedDevices();
          for (final d in devices) {
            if (d.address == saved.$1) {
              await _printerService.connect(d);
              connected = true;
              break;
            }
          }
        }

        if (!connected) {
          if (!mounted) return;
          final selected = await showPrinterPickerDialog(context, _printerService);
          if (selected == null) return;
          await _printerService.connect(selected);
        }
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
    return Scaffold(
      appBar: AppBar(title: const Text('Pembayaran')),
      body: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: ReceiptCard(order: widget.order),
            ),
          ),
          SafeArea(
            minimum: const EdgeInsets.all(16),
            child: Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context).popUntil((route) => route.isFirst),
                    child: const Text('SELESAI & SIMPAN'),
                  ),
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _isPrinting ? null : _print,
                    icon: const Icon(Icons.print),
                    label: Text(_isPrinting ? 'Mencetak...' : 'CETAK STRUK'),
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
