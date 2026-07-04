class SalesPoint {
  const SalesPoint({required this.period, required this.transactionCount, required this.totalRevenue});

  factory SalesPoint.fromJson(Map<String, dynamic> json) => SalesPoint(
        period: json['period'] as String,
        transactionCount: json['transaction_count'] as int,
        totalRevenue: (json['total_revenue'] as num).toDouble(),
      );

  final String period;
  final int transactionCount;
  final double totalRevenue;
}

class BestSeller {
  const BestSeller({required this.menuName, required this.totalQuantity, required this.totalRevenue});

  factory BestSeller.fromJson(Map<String, dynamic> json) => BestSeller(
        menuName: json['menu_name'] as String,
        totalQuantity: json['total_quantity'] as int,
        totalRevenue: (json['total_revenue'] as num).toDouble(),
      );

  final String menuName;
  final int totalQuantity;
  final double totalRevenue;
}

class ChannelBreakdown {
  const ChannelBreakdown({required this.channel, required this.transactionCount, required this.totalRevenue});

  factory ChannelBreakdown.fromJson(Map<String, dynamic> json) => ChannelBreakdown(
        channel: json['channel'] as String,
        transactionCount: json['transaction_count'] as int,
        totalRevenue: (json['total_revenue'] as num).toDouble(),
      );

  final String channel;
  final int transactionCount;
  final double totalRevenue;
}

class ShiftReportEntry {
  const ShiftReportEntry({
    required this.id,
    required this.cashierName,
    required this.openingBalance,
    required this.openedAt,
    required this.status,
    this.closingDifference,
  });

  factory ShiftReportEntry.fromJson(Map<String, dynamic> json) => ShiftReportEntry(
        id: json['id'] as int,
        cashierName: json['cashier_name'] as String? ?? '-',
        openingBalance: (json['opening_balance'] as num).toDouble(),
        openedAt: DateTime.parse(json['opened_at'] as String),
        status: json['status'] as String,
        closingDifference: (json['closing_difference'] as num?)?.toDouble(),
      );

  final int id;
  final String cashierName;
  final double openingBalance;
  final DateTime openedAt;
  final String status;
  final double? closingDifference;
}
