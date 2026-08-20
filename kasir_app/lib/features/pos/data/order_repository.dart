import '../../../core/network/api_client.dart';
import '../domain/cart_item.dart';
import '../domain/order.dart';

class OrderRepository {
  OrderRepository(this._api);

  final ApiClient _api;

  Future<OrderResult> create({
    required String channel,
    required List<CartItem> items,
    String? paymentMethod,
    double? receivedAmount,
    String? customerName,
    String? customerPhone,
    String? externalReference,
  }) async {
    final response = await _api.post('/orders', data: {
      'channel': channel,
      if (customerName != null && customerName.isNotEmpty) 'customer_name': customerName,
      if (customerPhone != null && customerPhone.isNotEmpty) 'customer_phone': customerPhone,
      if (externalReference != null && externalReference.isNotEmpty) 'external_reference': externalReference,
      'items': items.map((e) => e.toOrderPayload()).toList(),
      if (paymentMethod != null)
        'payment': {
          'method': paymentMethod,
          if (receivedAmount != null) 'received_amount': receivedAmount,
        },
    });

    return OrderResult.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<OrderResult>> history({
    String? channel,
    String? status,
    DateTime? dateFrom,
    DateTime? dateTo,
  }) async {
    final response = await _api.get('/orders', query: {
      if (channel != null) 'channel': channel,
      if (status != null) 'status': status,
      if (dateFrom != null) 'date_from': _dateOnly(dateFrom),
      if (dateTo != null) 'date_to': _dateOnly(dateTo),
    });
    final list = response['data'] as List;
    return list.map((e) => OrderResult.fromJson(e as Map<String, dynamic>)).toList();
  }

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<OrderResult> voidOrder(int orderId, String reason) async {
    final response = await _api.post('/orders/$orderId/void', data: {'reason': reason});
    return OrderResult.fromJson(response['data'] as Map<String, dynamic>);
  }
}
