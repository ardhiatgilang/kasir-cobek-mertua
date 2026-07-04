class OrderItemVariantResult {
  const OrderItemVariantResult({
    required this.variantGroupName,
    required this.variantName,
    required this.priceAdjustment,
  });

  factory OrderItemVariantResult.fromJson(Map<String, dynamic> json) => OrderItemVariantResult(
        variantGroupName: json['variant_group_name'] as String,
        variantName: json['variant_name'] as String,
        priceAdjustment: (json['price_adjustment'] as num).toDouble(),
      );

  final String variantGroupName;
  final String variantName;
  final double priceAdjustment;
}

class OrderItemResult {
  const OrderItemResult({
    required this.menuName,
    required this.unitPrice,
    required this.quantity,
    required this.subtotal,
    required this.variants,
    this.note,
  });

  factory OrderItemResult.fromJson(Map<String, dynamic> json) => OrderItemResult(
        menuName: json['menu_name'] as String,
        unitPrice: (json['unit_price'] as num).toDouble(),
        quantity: json['quantity'] as int,
        subtotal: (json['subtotal'] as num).toDouble(),
        note: json['note'] as String?,
        variants: (json['variants'] as List? ?? [])
            .map((e) => OrderItemVariantResult.fromJson(e as Map<String, dynamic>))
            .toList(),
      );

  final String menuName;
  final double unitPrice;
  final int quantity;
  final double subtotal;
  final String? note;
  final List<OrderItemVariantResult> variants;
}

class PaymentResult {
  const PaymentResult({
    required this.method,
    required this.amount,
    this.receivedAmount,
    this.changeAmount,
  });

  factory PaymentResult.fromJson(Map<String, dynamic> json) => PaymentResult(
        method: json['method'] as String,
        amount: (json['amount'] as num).toDouble(),
        receivedAmount: (json['received_amount'] as num?)?.toDouble(),
        changeAmount: (json['change_amount'] as num?)?.toDouble(),
      );

  final String method;
  final double amount;
  final double? receivedAmount;
  final double? changeAmount;
}

class OrderResult {
  const OrderResult({
    required this.id,
    required this.orderNumber,
    required this.channel,
    required this.status,
    required this.totalAmount,
    required this.items,
    required this.payment,
    required this.cashierName,
    required this.createdAt,
  });

  factory OrderResult.fromJson(Map<String, dynamic> json) => OrderResult(
        id: json['id'] as int,
        orderNumber: json['order_number'] as String,
        channel: json['channel'] as String,
        status: json['status'] as String,
        totalAmount: (json['total_amount'] as num).toDouble(),
        cashierName: json['cashier_name'] as String? ?? '',
        createdAt: DateTime.parse(json['created_at'] as String),
        items: (json['items'] as List? ?? [])
            .map((e) => OrderItemResult.fromJson(e as Map<String, dynamic>))
            .toList(),
        payment: json['payment'] != null && (json['payment'] as Map).isNotEmpty
            ? PaymentResult.fromJson(json['payment'] as Map<String, dynamic>)
            : null,
      );

  final int id;
  final String orderNumber;
  final String channel;
  final String status;
  final double totalAmount;
  final String cashierName;
  final DateTime createdAt;
  final List<OrderItemResult> items;
  final PaymentResult? payment;
}
