import 'package:blue_thermal_printer/blue_thermal_printer.dart';

import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../../features/pos/domain/order.dart';

/// Wraps `blue_thermal_printer` to print a receipt on a paired 58/80mm
/// Bluetooth thermal printer. Must be tested on a real device with a paired
/// printer — no emulator/Bluetooth simulation is available during development.
class ReceiptPrinterService {
  final _printer = BlueThermalPrinter.instance;

  Future<List<BluetoothDevice>> pairedDevices() => _printer.getBondedDevices();

  Future<bool> isConnected() async => await _printer.isConnected ?? false;

  Future<void> connect(BluetoothDevice device) => _printer.connect(device);

  Future<void> disconnect() => _printer.disconnect();

  Future<void> printReceipt(OrderResult order, {String storeName = 'Ayam Penyet Cobek Mertua'}) async {
    if (!await isConnected()) {
      throw StateError('Printer belum terhubung.');
    }

    _printer.printCustom(storeName, 2, 1);
    _printer.printNewLine();
    _printer.printCustom(order.orderNumber, 1, 1);
    _printer.printCustom('${_channelLabel(order.channel)} | ${order.cashierName}', 0, 1);
    _printer.printCustom(formatDateTime(order.createdAt), 0, 1);
    _printer.printCustom('--------------------------------', 0, 1);

    for (final item in order.items) {
      _printer.printLeftRight('${item.quantity}x ${item.menuName}', formatRupiah(item.subtotal), 1);
      for (final variant in item.variants) {
        _printer.printCustom('   ${variant.variantName}', 0, 0);
      }
      if (item.note != null && item.note!.isNotEmpty) {
        _printer.printCustom('   Catatan: ${item.note}', 0, 0);
      }
    }

    _printer.printCustom('--------------------------------', 0, 1);
    _printer.printLeftRight('TOTAL', formatRupiah(order.totalAmount), 2);

    final payment = order.payment;
    if (payment != null) {
      _printer.printLeftRight(_methodLabel(payment.method), formatRupiah(payment.amount), 1);
      if (payment.receivedAmount != null) {
        _printer.printLeftRight('Diterima', formatRupiah(payment.receivedAmount!), 0);
        _printer.printLeftRight('Kembali', formatRupiah(payment.changeAmount ?? 0), 0);
      }
    }

    _printer.printNewLine();
    _printer.printCustom('Terima kasih!', 0, 1);
    _printer.printNewLine();
    _printer.printNewLine();
  }

  String _channelLabel(String channel) => switch (channel) {
        'dine_in' => 'Dine-in',
        'takeaway' => 'Takeaway',
        'online' => 'Online',
        _ => channel,
      };

  String _methodLabel(String method) => switch (method) {
        'cash' => 'Tunai',
        'qris' => 'QRIS',
        'digital_wallet' => 'E-Wallet',
        _ => method,
      };
}
