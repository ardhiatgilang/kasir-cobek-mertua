import 'dart:io';
import 'dart:typed_data';

import 'package:excel/excel.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../features/expenses/domain/expense.dart';
import '../../features/pos/domain/order.dart';
import '../../features/reports/domain/report_models.dart';
import 'channel_labels.dart';
import 'date_formatter.dart';

/// Builds a simple "Pemasukan & Pengeluaran" workbook for the given period —
/// one section listing menu items sold (from the best-sellers breakdown) and
/// one listing recorded expenses, closed off with the day's cash totals.
Uint8List? _buildIncomeExpenseWorkbook({
  required String periodLabel,
  required List<BestSeller> income,
  required List<Expense> expenses,
}) {
  final workbook = Excel.createExcel();
  const sheetName = 'Laporan';
  final defaultSheet = workbook.getDefaultSheet();
  if (defaultSheet != null && defaultSheet != sheetName) {
    workbook.rename(defaultSheet, sheetName);
  }
  final sheet = workbook[sheetName];

  sheet.appendRow([TextCellValue('Laporan Pemasukan & Pengeluaran')]);
  sheet.appendRow([TextCellValue(periodLabel)]);
  sheet.appendRow([]);

  sheet.appendRow([TextCellValue('PEMASUKAN')]);
  sheet.appendRow([
    TextCellValue('No'),
    TextCellValue('Menu'),
    TextCellValue('Qty'),
    TextCellValue('Harga/Porsi'),
    TextCellValue('Total'),
  ]);
  var no = 1;
  var totalIncome = 0.0;
  for (final item in income) {
    final unitPrice = item.totalQuantity > 0 ? item.totalRevenue / item.totalQuantity : 0.0;
    sheet.appendRow([
      IntCellValue(no++),
      TextCellValue(item.menuName),
      IntCellValue(item.totalQuantity),
      DoubleCellValue(unitPrice),
      DoubleCellValue(item.totalRevenue),
    ]);
    totalIncome += item.totalRevenue;
  }
  if (income.isEmpty) {
    sheet.appendRow([TextCellValue('Belum ada pemasukan.')]);
  }
  sheet.appendRow([]);

  sheet.appendRow([TextCellValue('PENGELUARAN')]);
  sheet.appendRow([
    TextCellValue('No'),
    TextCellValue('Keterangan'),
    TextCellValue('Tanggal'),
    TextCellValue('Jumlah'),
  ]);
  no = 1;
  var totalExpense = 0.0;
  for (final expense in expenses) {
    sheet.appendRow([
      IntCellValue(no++),
      TextCellValue(expense.description),
      TextCellValue(formatDate(expense.expenseDate)),
      DoubleCellValue(expense.amount),
    ]);
    totalExpense += expense.amount;
  }
  if (expenses.isEmpty) {
    sheet.appendRow([TextCellValue('Belum ada pengeluaran.')]);
  }
  sheet.appendRow([]);

  sheet.appendRow([TextCellValue('Total Pemasukan'), DoubleCellValue(totalIncome)]);
  sheet.appendRow([TextCellValue('Total Pengeluaran'), DoubleCellValue(totalExpense)]);
  sheet.appendRow([TextCellValue('Total Akhir Kas Harian'), DoubleCellValue(totalIncome - totalExpense)]);

  final bytes = workbook.save();
  return bytes == null ? null : Uint8List.fromList(bytes);
}

String _fileNameFor(String periodLabel) {
  final safeLabel = periodLabel.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '_');
  return 'laporan_$safeLabel.xlsx';
}

/// Opens the OS share sheet (send via Drive, Gmail, WhatsApp, etc).
Future<void> shareIncomeExpenseReport({
  required String periodLabel,
  required List<BestSeller> income,
  required List<Expense> expenses,
}) async {
  final bytes = _buildIncomeExpenseWorkbook(periodLabel: periodLabel, income: income, expenses: expenses);
  if (bytes == null) return;

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${_fileNameFor(periodLabel)}');
  await file.writeAsBytes(bytes, flush: true);

  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: 'Laporan Pemasukan & Pengeluaran - $periodLabel'),
  );
}

/// Opens Android's native Save-As dialog so the file lands directly on
/// device storage (e.g. Download), with no share-target app required.
Future<bool> saveIncomeExpenseReportToDevice({
  required String periodLabel,
  required List<BestSeller> income,
  required List<Expense> expenses,
}) async {
  final bytes = _buildIncomeExpenseWorkbook(periodLabel: periodLabel, income: income, expenses: expenses);
  if (bytes == null) return false;

  final path = await FilePicker.saveFile(
    dialogTitle: 'Simpan Laporan',
    fileName: _fileNameFor(periodLabel),
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
    bytes: bytes,
  );

  return path != null;
}

/// Builds a "Pemasukan" workbook listing individual transactions — used by
/// the kasir role, which can read its own orders but not the owner-only
/// menu-breakdown report that [_buildIncomeExpenseWorkbook] relies on.
Uint8List? _buildOrdersWorkbook({
  required String periodLabel,
  required List<OrderResult> orders,
}) {
  final workbook = Excel.createExcel();
  const sheetName = 'Pemasukan';
  final defaultSheet = workbook.getDefaultSheet();
  if (defaultSheet != null && defaultSheet != sheetName) {
    workbook.rename(defaultSheet, sheetName);
  }
  final sheet = workbook[sheetName];

  sheet.appendRow([TextCellValue('Laporan Pemasukan')]);
  sheet.appendRow([TextCellValue(periodLabel)]);
  sheet.appendRow([]);

  sheet.appendRow([
    TextCellValue('No'),
    TextCellValue('No. Transaksi'),
    TextCellValue('Channel'),
    TextCellValue('Waktu'),
    TextCellValue('Status'),
    TextCellValue('Total'),
  ]);

  var no = 1;
  var total = 0.0;
  for (final order in orders) {
    final isVoid = order.status == 'void';
    sheet.appendRow([
      IntCellValue(no++),
      TextCellValue(order.orderNumber),
      TextCellValue(channelLabel(order.channel)),
      TextCellValue(formatDateTime(order.createdAt)),
      TextCellValue(isVoid ? 'Dibatalkan' : 'Lunas'),
      DoubleCellValue(order.totalAmount),
    ]);
    if (!isVoid) total += order.totalAmount;
  }
  if (orders.isEmpty) {
    sheet.appendRow([TextCellValue('Belum ada pemasukan.')]);
  }
  sheet.appendRow([]);
  sheet.appendRow([TextCellValue('Total Pemasukan'), DoubleCellValue(total)]);

  final bytes = workbook.save();
  return bytes == null ? null : Uint8List.fromList(bytes);
}

/// Opens the OS share sheet for a kasir-scoped transactions report.
Future<void> shareIncomeReport({
  required String periodLabel,
  required List<OrderResult> orders,
}) async {
  final bytes = _buildOrdersWorkbook(periodLabel: periodLabel, orders: orders);
  if (bytes == null) return;

  final dir = await getTemporaryDirectory();
  final file = File('${dir.path}/${_fileNameFor(periodLabel)}');
  await file.writeAsBytes(bytes, flush: true);

  await SharePlus.instance.share(
    ShareParams(files: [XFile(file.path)], subject: 'Laporan Pemasukan - $periodLabel'),
  );
}

/// Opens Android's native Save-As dialog for a kasir-scoped transactions report.
Future<bool> saveIncomeReportToDevice({
  required String periodLabel,
  required List<OrderResult> orders,
}) async {
  final bytes = _buildOrdersWorkbook(periodLabel: periodLabel, orders: orders);
  if (bytes == null) return false;

  final path = await FilePicker.saveFile(
    dialogTitle: 'Simpan Laporan',
    fileName: _fileNameFor(periodLabel),
    type: FileType.custom,
    allowedExtensions: ['xlsx'],
    bytes: bytes,
  );

  return path != null;
}
