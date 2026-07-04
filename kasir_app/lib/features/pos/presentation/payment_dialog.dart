import 'package:flutter/material.dart';

import '../../../core/utils/currency_formatter.dart';

class PaymentResultInput {
  PaymentResultInput({required this.method, this.receivedAmount});
  final String method;
  final double? receivedAmount;
}

Future<PaymentResultInput?> showPaymentDialog(BuildContext context, double total) {
  return showModalBottomSheet<PaymentResultInput>(
    context: context,
    isScrollControlled: true,
    builder: (context) => _PaymentSheet(total: total),
  );
}

class _PaymentSheet extends StatefulWidget {
  const _PaymentSheet({required this.total});
  final double total;

  @override
  State<_PaymentSheet> createState() => _PaymentSheetState();
}

class _PaymentSheetState extends State<_PaymentSheet> {
  String _method = 'cash';
  final _receivedController = TextEditingController();

  @override
  void dispose() {
    _receivedController.dispose();
    super.dispose();
  }

  double get _received => double.tryParse(_receivedController.text) ?? 0;
  double get _change => _received - widget.total;

  bool get _canSubmit => _method != 'cash' || _received >= widget.total;

  void _submit() {
    if (!_canSubmit) return;
    Navigator.of(context).pop(PaymentResultInput(
      method: _method,
      receivedAmount: _method == 'cash' ? _received : null,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Total Tagihan', style: Theme.of(context).textTheme.bodyMedium),
          Text(
            formatRupiah(widget.total),
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          SegmentedButton<String>(
            segments: const [
              ButtonSegment(value: 'cash', label: Text('Tunai'), icon: Icon(Icons.payments)),
              ButtonSegment(value: 'qris', label: Text('QRIS'), icon: Icon(Icons.qr_code)),
              ButtonSegment(value: 'digital_wallet', label: Text('E-Wallet'), icon: Icon(Icons.account_balance_wallet)),
            ],
            selected: {_method},
            onSelectionChanged: (s) => setState(() => _method = s.first),
          ),
          if (_method == 'cash') ...[
            const SizedBox(height: 16),
            TextField(
              controller: _receivedController,
              autofocus: true,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Uang diterima (Rp)'),
              onChanged: (_) => setState(() {}),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text('Kembalian'),
                Text(
                  formatRupiah(_change > 0 ? _change : 0),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ],
          const SizedBox(height: 20),
          FilledButton(
            onPressed: _canSubmit ? _submit : null,
            child: const Text('Konfirmasi Pembayaran'),
          ),
        ],
      ),
    );
  }
}
