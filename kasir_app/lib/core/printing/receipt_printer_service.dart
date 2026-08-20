import 'package:blue_thermal_printer/blue_thermal_printer.dart';

import '../utils/channel_labels.dart';
import '../utils/currency_formatter.dart';
import '../utils/date_formatter.dart';
import '../../features/pos/domain/order.dart';
import '../../features/pos/domain/receipt_fields.dart';

/// Wraps `blue_thermal_printer` to print a receipt on a paired 58/80mm
/// Bluetooth thermal printer. Must be tested on a real device with a paired
/// printer — no emulator/Bluetooth simulation is available during development.
class ReceiptPrinterService {
  final _printer = BlueThermalPrinter.instance;

  Future<List<BluetoothDevice>> pairedDevices() => _printer.getBondedDevices();

  Future<bool> isConnected() async => await _printer.isConnected ?? false;

  Future<void> connect(BluetoothDevice device) => _printer.connect(device);

  Future<void> disconnect() => _printer.disconnect();

  Future<void> printReceipt(
    OrderResult order, {
    String storeName = 'Warung Cobek Mertua',
    String tagline = 'Pedasnya Nagih!',
  }) async {
    if (!await isConnected()) {
      throw StateError('Printer belum terhubung.');
    }

    _printer.printCustom(storeName, 2, 1);
    _printer.printCustom(tagline, 0, 1);
    _printer.printCustom('--------------------------------', 0, 1);
    _printer.printCustom(receiptTitle(order.channel), 1, 1);
    _printer.printLeftRight('No. Nota', order.orderNumber, 0);
    _printer.printLeftRight('Tanggal', formatDate(order.createdAt), 0);
    _printer.printLeftRight('Waktu', formatTime(order.createdAt), 0);
    _printer.printLeftRight('Kasir', order.cashierName, 0);
    for (final field in receiptExtraFields(order)) {
      _printer.printLeftRight(field.$1, field.$2, 0);
    }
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
    _printer.printLeftRight('Subtotal', formatRupiah(order.totalAmount), 0);
    _printer.printLeftRight('TOTAL', formatRupiah(order.totalAmount), 2);

    final payment = order.payment;
    final isPlatformSettled = kPlatformSettledChannels.contains(order.channel);
    _printer.printLeftRight(
      'Pembayaran',
      isPlatformSettled ? _channelLabel(order.channel) : (payment != null ? _methodLabel(payment.method) : '-'),
      0,
    );
    _printer.printLeftRight('Status', 'LUNAS', 0);

    if (payment != null && payment.receivedAmount != null) {
      _printer.printLeftRight('Diterima', formatRupiah(payment.receivedAmount!), 0);
      _printer.printLeftRight('Kembali', formatRupiah(payment.changeAmount ?? 0), 0);
    }

    _printer.printNewLine();
    _printer.printCustom('TERIMA KASIH', 0, 1);
    _printer.printNewLine();
    _printer.printNewLine();
  }

  String _channelLabel(String channel) => switch (channel) {
        'dine_in' => 'Dine-in',
        'takeaway' => 'Takeaway',
        'gofood' => 'GoFood',
        'grabfood' => 'GrabFood',
        'shopeefood' => 'ShopeeFood',
        'whatsapp' => 'WhatsApp',
        _ => channel,
      };

  String _methodLabel(String method) => switch (method) {
        'cash' => 'Tunai',
        'qris' => 'QRIS',
        'digital_wallet' => 'E-Wallet',
        _ => method,
      };
}
