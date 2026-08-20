import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/printing/printer_picker_dialog.dart';
import '../../../core/printing/receipt_printer_service.dart';
import '../../../core/storage/printer_prefs_storage.dart';
import '../../auth/presentation/auth_controller.dart';
import '../../expenses/presentation/expenses_screen.dart';
import '../../order_history/presentation/order_history_screen.dart';
import '../../shift/presentation/close_shift_screen.dart';
import 'change_password_dialog.dart';

class SettingsScreen extends ConsumerStatefulWidget {
  const SettingsScreen({super.key});

  @override
  ConsumerState<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends ConsumerState<SettingsScreen> {
  final _printerService = ReceiptPrinterService();
  final _printerPrefs = PrinterPrefsStorage();
  (String, String)? _selectedPrinter;

  @override
  void initState() {
    super.initState();
    _loadPrinter();
  }

  Future<void> _loadPrinter() async {
    final saved = await _printerPrefs.read();
    if (mounted) setState(() => _selectedPrinter = saved);
  }

  Future<void> _pickPrinter() async {
    try {
      final selected = await showPrinterPickerDialog(context, _printerService);
      if (selected == null) return;

      final address = selected.address;
      if (address == null) return;

      await _printerPrefs.save(address: address, name: selected.name);
      if (mounted) setState(() => _selectedPrinter = (address, selected.name ?? address));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Printer tidak tersedia: $e')));
      }
    }
  }

  void _showAboutInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tentang Aplikasi'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Kasir Ayam Penyet Cobek Mertua'),
            const SizedBox(height: 4),
            const Text('Versi 1.0.0'),
            const SizedBox(height: 12),
            const Text('© 2026 Ayam Penyet Cobek Mertua'),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Tutup')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);
    final userName = authState is AuthAuthenticated ? authState.user.name : '';

    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: ListView(
        children: [
          ListTile(
            leading: const Icon(Icons.person_outline),
            title: Text(userName),
            subtitle: const Text('Kasir'),
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.print_outlined),
            title: const Text('Printer'),
            subtitle: Text(_selectedPrinter?.$2 ?? 'Belum dipilih'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _pickPrinter,
          ),
          ListTile(
            leading: const Icon(Icons.lock_outline),
            title: const Text('Ganti Password'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => showChangePasswordDialog(context, ref),
          ),
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: const Text('Tentang Aplikasi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: _showAboutInfo,
          ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.payments_outlined),
            title: const Text('Pengeluaran'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const ExpensesScreen()),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.receipt_long_outlined),
            title: const Text('Riwayat Transaksi'),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => const OrderHistoryScreen()),
            ),
          ),
          if (authState is AuthAuthenticated && authState.activeShiftId != null)
            ListTile(
              leading: const Icon(Icons.point_of_sale_outlined),
              title: const Text('Tutup Kasir'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(builder: (_) => CloseShiftScreen(shiftId: authState.activeShiftId!)),
              ),
            ),
          const Divider(),
          ListTile(
            leading: const Icon(Icons.logout, color: Colors.red),
            title: const Text('Keluar', style: TextStyle(color: Colors.red)),
            onTap: () => ref.read(authControllerProvider.notifier).logout(),
          ),
        ],
      ),
    );
  }
}
