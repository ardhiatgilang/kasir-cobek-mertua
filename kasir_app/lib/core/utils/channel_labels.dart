import 'package:flutter/material.dart';

const List<(String value, String label)> kAllChannels = [
  ('dine_in', 'Dine-in'),
  ('takeaway', 'Takeaway'),
  ('gofood', 'GoFood'),
  ('grabfood', 'GrabFood'),
  ('shopeefood', 'ShopeeFood'),
  ('whatsapp', 'WhatsApp'),
];

const List<String> kOnlineChannels = ['gofood', 'grabfood', 'shopeefood', 'whatsapp'];

/// Channels where the platform itself collects payment from the customer and
/// settles with the warung later — the cashier doesn't pick a method. WhatsApp
/// orders are paid directly to the warung (cash/transfer/QRIS), so they still
/// go through the payment dialog like Dine-in/Takeaway.
const List<String> kPlatformSettledChannels = ['gofood', 'grabfood', 'shopeefood'];

String channelLabel(String channel) => kAllChannels
    .firstWhere((c) => c.$1 == channel, orElse: () => (channel, channel))
    .$2;

IconData channelIcon(String channel) => switch (channel) {
      'dine_in' => Icons.restaurant,
      'takeaway' => Icons.shopping_bag_outlined,
      'gofood' => Icons.delivery_dining,
      'grabfood' => Icons.two_wheeler,
      'shopeefood' => Icons.storefront,
      'whatsapp' => Icons.chat_outlined,
      _ => Icons.receipt_long,
    };
