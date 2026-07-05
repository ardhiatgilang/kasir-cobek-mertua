import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../menu/domain/menu.dart';
import '../domain/cart_item.dart';
import 'cart_controller.dart';
import 'payment_dialog.dart';
import 'receipt_screen.dart';
import 'variant_picker_dialog.dart';

final menuListProvider =
    FutureProvider.autoDispose((ref) => ref.watch(menuRepositoryProvider).menus(activeOnly: true));

class PosScreen extends ConsumerStatefulWidget {
  const PosScreen({super.key});

  @override
  ConsumerState<PosScreen> createState() => _PosScreenState();
}

class _PosScreenState extends ConsumerState<PosScreen> {
  String _channel = 'dine_in';
  bool _isCheckingOut = false;

  Future<void> _onMenuTap(Menu menu) async {
    if (menu.isOutOfStock) return;

    if (menu.variantGroups.isEmpty) {
      ref.read(cartControllerProvider.notifier).add(
            CartItem(id: 0, menu: menu, quantity: 1, selectedVariants: const []),
          );
      return;
    }

    final result = await showVariantPickerDialog(context, menu);
    if (result == null) return;

    ref.read(cartControllerProvider.notifier).add(
          CartItem(
            id: 0,
            menu: menu,
            quantity: result.quantity,
            selectedVariants: result.selectedVariants,
            note: result.note,
          ),
        );
  }

  Future<void> _checkout() async {
    final cart = ref.read(cartControllerProvider);
    if (cart.isEmpty) return;

    final total = ref.read(cartControllerProvider.notifier).total;
    final payment = await showPaymentDialog(context, total);
    if (payment == null) return;

    setState(() => _isCheckingOut = true);
    try {
      final order = await ref.read(orderRepositoryProvider).create(
            channel: _channel,
            items: cart,
            paymentMethod: payment.method,
            receivedAmount: payment.receivedAmount,
          );

      ref.read(cartControllerProvider.notifier).clear();
      ref.invalidate(menuListProvider); // refresh stock numbers

      if (!mounted) return;
      Navigator.of(context).push(MaterialPageRoute(builder: (_) => ReceiptScreen(order: order)));
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e.toString())));
      }
    } finally {
      if (mounted) setState(() => _isCheckingOut = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final menusAsync = ref.watch(menuListProvider);
    final cart = ref.watch(cartControllerProvider);
    final cartTotal = ref.read(cartControllerProvider.notifier).total;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Kasir'),
        actions: [
          IconButton(
            onPressed: cart.isEmpty ? null : () => _showCartSheet(context),
            icon: Badge(
              label: Text('${cart.length}'),
              isLabelVisible: cart.isNotEmpty,
              child: const Icon(Icons.shopping_cart),
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'dine_in', label: Text('Dine-in')),
                ButtonSegment(value: 'takeaway', label: Text('Takeaway')),
                ButtonSegment(value: 'online', label: Text('Online')),
              ],
              selected: {_channel},
              onSelectionChanged: (s) => setState(() => _channel = s.first),
            ),
          ),
          Expanded(
            child: menusAsync.when(
              loading: () => const Center(child: CircularProgressIndicator()),
              error: (e, _) => Center(child: Text('Gagal memuat menu: $e')),
              data: (menus) => RefreshIndicator(
                onRefresh: () async => ref.invalidate(menuListProvider),
                child: GridView.builder(
                  padding: const EdgeInsets.all(16),
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 1.3,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: menus.length,
                  itemBuilder: (context, index) => _MenuCard(menu: menus[index], onTap: () => _onMenuTap(menus[index])),
                ),
              ),
            ),
          ),
          if (cart.isNotEmpty)
            SafeArea(
              minimum: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      '${ref.read(cartControllerProvider.notifier).itemCount} item • ${formatRupiah(cartTotal)}',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  FilledButton(
                    onPressed: _isCheckingOut ? null : _checkout,
                    child: _isCheckingOut
                        ? const SizedBox(
                            height: 18,
                            width: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                          )
                        : const Text('Bayar'),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  void _showCartSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => const _CartSheet(),
    );
  }
}

class _MenuCard extends StatelessWidget {
  const _MenuCard({required this.menu, required this.onTap});

  final Menu menu;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final outOfStock = menu.isOutOfStock;

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: outOfStock ? null : onTap,
        child: Opacity(
          opacity: outOfStock ? 0.5 : 1,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  menu.name,
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(formatRupiah(menu.price)),
                    if (menu.tracksStock)
                      Text(
                        outOfStock ? 'Habis' : 'Stok ${menu.stock}',
                        style: TextStyle(
                          fontSize: 11,
                          color: outOfStock ? Colors.red : Colors.grey,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CartSheet extends ConsumerWidget {
  const _CartSheet();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final cart = ref.watch(cartControllerProvider);
    final controller = ref.read(cartControllerProvider.notifier);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Keranjang', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          ConstrainedBox(
            constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.5),
            child: ListView.separated(
              shrinkWrap: true,
              itemCount: cart.length,
              separatorBuilder: (_, _) => const Divider(),
              itemBuilder: (context, index) {
                final item = cart[index];
                return ListTile(
                  contentPadding: EdgeInsets.zero,
                  title: Text(item.menu.name),
                  subtitle: Text([
                    ...item.selectedVariants.map((v) => v.name),
                    if (item.note != null && item.note!.isNotEmpty) item.note!,
                  ].join(' • ')),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed: () => controller.updateQuantity(item.id, item.quantity - 1),
                      ),
                      Text('${item.quantity}'),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed: () => controller.updateQuantity(item.id, item.quantity + 1),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              Text(formatRupiah(controller.total), style: const TextStyle(fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: () {
              controller.clear();
              Navigator.of(context).pop();
            },
            child: const Text('Kosongkan Keranjang'),
          ),
        ],
      ),
    );
  }
}
