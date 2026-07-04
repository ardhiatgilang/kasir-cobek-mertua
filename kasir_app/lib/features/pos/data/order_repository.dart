import '../../../core/network/api_client.dart';
import '../domain/cart_item.dart';
import '../domain/order.dart';

class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<OrderResult> create({
    required String channel,
    required List<CartItem> items,
    required String paymentMethod,
    double? receivedAmount,
    String? customerName,
  }) async {
    final response = await _api.post('/orders', data: {
      'channel': channel,
      if (customerName != null && customerName.isNotEmpty) 'customer_name': customerName,
      'items': items.map((e) => e.toOrderPayload()).toList(),
      'payment': {
        'method': paymentMethod,
        if (receivedAmount != null) 'received_amount': receivedAmount,
      },
    });

    return OrderResult.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<OrderResult>> history() async {
    final response = await _api.get('/orders');
    final data = response['data'] as Map<String, dynamic>;
    final list = data['data'] as List; // paginated envelope
    return list.map((e) => OrderResult.fromJson(e as Map<String, dynamic>)).toList();
  }
}
