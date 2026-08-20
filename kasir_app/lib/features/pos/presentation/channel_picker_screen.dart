import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/utils/channel_labels.dart';
import 'cart_controller.dart';
import 'pos_screen.dart';

const Map<String, Color> _channelColors = {
  'dine_in': Color(0xFF2196F3),
  'takeaway': Color(0xFFFF9800),
  'gofood': Color(0xFF00AA13),
  'grabfood': Color(0xFF00B14F),
  'shopeefood': Color(0xFFEE4D2D),
  'whatsapp': Color(0xFF25D366),
};

const Map<String, String> _channelDescriptions = {
  'dine_in': 'Makan di tempat',
  'takeaway': 'Bungkus / Bawa pulang',
  'gofood': 'Pesanan dari GoFood',
  'grabfood': 'Pesanan dari GrabFood',
  'shopeefood': 'Pesanan dari ShopeeFood',
  'whatsapp': 'Pesanan via WhatsApp',
};

class ChannelPickerScreen extends ConsumerWidget {
  const ChannelPickerScreen({super.key});

  void _selectChannel(BuildContext context, WidgetRef ref, String channel) {
    // Starting a fresh transaction — drop any leftover items from a
    // previously abandoned (un-checked-out) channel selection.
    ref.read(cartControllerProvider.notifier).clear();
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PosScreen(channel: channel)),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaksi'),
        actions: [
          IconButton(icon: const Icon(Icons.search), onPressed: () {}),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Pilih Sumber Order', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              'Pilih sumber order terlebih dahulu',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
            const SizedBox(height: 20),
            Expanded(
              child: GridView.builder(
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  childAspectRatio: 1.15,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                ),
                itemCount: kAllChannels.length,
                itemBuilder: (context, index) {
                  final channel = kAllChannels[index].$1;
                  return _ChannelCard(
                    channel: channel,
                    label: kAllChannels[index].$2,
                    description: _channelDescriptions[channel] ?? '',
                    color: _channelColors[channel] ?? Theme.of(context).colorScheme.primary,
                    onTap: () => _selectChannel(context, ref, channel),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChannelCard extends StatelessWidget {
  const _ChannelCard({
    required this.channel,
    required this.label,
    required this.description,
    required this.color,
    required this.onTap,
  });

  final String channel;
  final String label;
  final String description;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.12), shape: BoxShape.circle),
                child: Icon(channelIcon(channel), color: color),
              ),
              const SizedBox(height: 12),
              Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 2),
              Text(
                description,
                style: const TextStyle(fontSize: 12, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
