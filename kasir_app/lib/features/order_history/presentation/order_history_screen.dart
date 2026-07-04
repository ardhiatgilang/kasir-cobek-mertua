import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/providers.dart';
import '../../../core/utils/currency_formatter.dart';
import '../../../core/utils/date_formatter.dart';

final orderHistoryProvider = FutureProvider.autoDispose((ref) => ref.watch(orderRepositoryProvider).history());

class OrderHistoryScreen extends ConsumerWidget {
  const OrderHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ordersAsync = ref.watch(orderHistoryProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Riwayat Transaksi')),
      body: ordersAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Gagal memuat riwayat: $e')),
        data: (orders) {
          if (orders.isEmpty) {
            return const Center(child: Text('Belum ada transaksi.'));
          }
          return RefreshIndicator(
            onRefresh: () async => ref.invalidate(orderHistoryProvider),
            child: ListView.separated(
              itemCount: orders.length,
              separatorBuilder: (_, _) => const Divider(height: 1),
              itemBuilder: (context, index) {
                final order = orders[index];
                final isVoid = order.status == 'void';
                return ListTile(
                  title: Text(order.orderNumber),
                  subtitle: Text('${_channelLabel(order.channel)} • ${formatDateTime(order.createdAt)}'),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        formatRupiah(order.totalAmount),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          decoration: isVoid ? TextDecoration.lineThrough : null,
                        ),
                      ),
                      if (isVoid)
                        const Text('Dibatalkan', style: TextStyle(fontSize: 11, color: Colors.red)),
                    ],
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _channelLabel(String channel) => switch (channel) {
        'dine_in' => 'Dine-in',
        'takeaway' => 'Takeaway',
        'online' => 'Online',
        _ => channel,
      };
}
