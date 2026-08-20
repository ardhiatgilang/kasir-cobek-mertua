import 'package:blue_thermal_printer/blue_thermal_printer.dart';
import 'package:flutter/material.dart';

import 'receipt_printer_service.dart';

Future<BluetoothDevice?> showPrinterPickerDialog(
  BuildContext context,
  ReceiptPrinterService printerService,
) async {
  final devices = await printerService.pairedDevices();
  if (!context.mounted) return null;

  return showDialog<BluetoothDevice>(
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
}
