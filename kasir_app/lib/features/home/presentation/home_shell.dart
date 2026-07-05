import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/presentation/auth_controller.dart';
import '../../menu/presentation/menu_management_screen.dart';
import '../../order_history/presentation/order_history_screen.dart';
import '../../pos/presentation/pos_screen.dart';
import '../../reports/presentation/reports_screen.dart';
import '../../shift/presentation/close_shift_screen.dart';
import '../../shift/presentation/open_shift_screen.dart';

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

    return _KasirHome(shiftId: authState.activeShiftId!);
  }
}

class _KasirHome extends ConsumerStatefulWidget {
  const _KasirHome({required this.shiftId});
  final int shiftId;

  @override
  ConsumerState<_KasirHome> createState() => _KasirHomeState();
}

class _KasirHomeState extends ConsumerState<_KasirHome> {
  int _tabIndex = 0;

  @override
  Widget build(BuildContext context) {
    final tabs = [
      const PosScreen(),
      const OrderHistoryScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          tabs[_tabIndex],
          Positioned(
            top: MediaQuery.of(context).padding.top + 4,
            right: 8,
            child: SafeArea(
              child: PopupMenuButton<String>(
                icon: const Icon(Icons.more_vert),
                onSelected: (value) async {
                  if (value == 'close_shift') {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => CloseShiftScreen(shiftId: widget.shiftId)),
                    );
                  } else if (value == 'logout') {
                    await ref.read(authControllerProvider.notifier).logout();
                  }
                },
                itemBuilder: (context) => const [
                  PopupMenuItem(value: 'close_shift', child: Text('Tutup Kasir')),
                  PopupMenuItem(value: 'logout', child: Text('Keluar')),
                ],
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.point_of_sale), label: 'Kasir'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Riwayat'),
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
      const MenuManagementScreen(),
      const OrderHistoryScreen(),
    ];

    return Scaffold(
      body: Stack(
        children: [
          tabs[_tabIndex],
          Positioned(
            top: MediaQuery.of(context).padding.top + 4,
            right: 8,
            child: SafeArea(
              child: IconButton(
                icon: const Icon(Icons.logout),
                onPressed: () => ref.read(authControllerProvider.notifier).logout(),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (i) => setState(() => _tabIndex = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.bar_chart), label: 'Laporan'),
          NavigationDestination(icon: Icon(Icons.restaurant_menu), label: 'Menu'),
          NavigationDestination(icon: Icon(Icons.receipt_long), label: 'Riwayat'),
        ],
      ),
    );
  }
}
