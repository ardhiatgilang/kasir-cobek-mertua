import '../../../core/utils/channel_labels.dart';
import 'order.dart';

/// Shared struk layout rules — used by both the on-screen Pembayaran screen
/// and the printed Bluetooth receipt, so the two stay in sync.
String receiptTitle(String channel) =>
    kOnlineChannels.contains(channel) ? 'STRUK PESANAN ONLINE' : 'STRUK PEMBAYARAN';

/// Channel-specific rows shown between the cashier/date block and the item
/// table (e.g. "Sumber Pesanan" + "No. Order" for GoFood, "No. HP" for
/// WhatsApp). Deliberately excludes table number (never tracked) and
/// WhatsApp orderer name/address (asked to be dropped from the struk).
List<(String label, String value)> receiptExtraFields(OrderResult order) {
  final fields = <(String, String)>[];

  if (order.channel == 'takeaway') {
    fields.add(('Tipe Pesanan', 'TAKE AWAY'));
  } else if (kPlatformSettledChannels.contains(order.channel)) {
    fields.add(('Sumber Pesanan', channelLabel(order.channel)));
    if (order.externalReference != null && order.externalReference!.isNotEmpty) {
      fields.add(('No. Order', order.externalReference!));
    }
  } else if (order.channel == 'whatsapp') {
    fields.add(('Sumber Pesanan', 'WhatsApp'));
    if (order.customerPhone != null && order.customerPhone!.isNotEmpty) {
      fields.add(('No. HP', order.customerPhone!));
    }
  }

  return fields;
}
