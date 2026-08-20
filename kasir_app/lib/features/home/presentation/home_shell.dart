import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../dashboard/presentation/dashboard_screen.dart';
import '../../expenses/presentation/expenses_screen.dart';
import '../../menu/presentation/menu_management_screen.dart';
import '../../pos/presentation/channel_picker_screen.dart';
import '../../reports/presentation/laporan_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import '../../settings/presentation/profile_screen.dart';
import '../../settings/presentation/settings_screen.dart';
import '../../shift/presentation/open_shift_screen.dart';
import '../../stock/presentation/daily_stock_screen.dart';

class HomeShell extends ConsumerWidget {
  const HomeShell({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authControllerProvider);

    if (authState is! AuthAuthenticated) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (authState.user.isOwner) {
      return const _OwnerHome();
    }

    if (authState.activeShiftId == null) {
      return const OpenShiftScreen();
    }

    return const _KasirHome();
  }
}

class _KasirHome extends ConsumerStatefulWidget {
  const _KasirHome();

  @override
  ConsumerState<_KasirHome> createState() => _KasirHomeState();
}

class _KasirHomeState extends ConsumerState<_KasirHome> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const DashboardScreen(),
      const ChannelPickerScreen(),
      const DailyStockScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: tabs[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Transaksi'),
          NavigationDestination(icon: Icon(Icons.inventory_2_outlined), label: 'Stok'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Pengaturan'),
        ],
      ),
    );
  }
}

class _OwnerHome extends ConsumerStatefulWidget {
  const _OwnerHome();

  @override
  ConsumerState<_OwnerHome> createState() => _OwnerHomeState();
}

class _OwnerHomeState extends ConsumerState<_OwnerHome> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const ReportsScreen(),
      const LaporanScreen(),
      const MenuManagementScreen(),
      const ExpensesScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: tabs[_tabIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.dashboard_outlined), label: 'Dashboard'),
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.payments_outlined), label: 'Pengeluaran'),
          NavigationDestination(icon: Icon(Icons.person_outline), label: 'Profil'),
        ],
      ),
    );
  }
}
