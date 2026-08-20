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

class DashboardSummary {
  const DashboardSummary({
    required this.transactionCountToday,
    required this.transactionCountYesterday,
    required this.revenueToday,
    required this.revenueYesterday,
    required this.expenseToday,
    required this.expenseYesterday,
  });

  factory DashboardSummary.fromJson(Map<String, dynamic> json) => DashboardSummary(
        transactionCountToday: json['transaction_count_today'] as int,
        transactionCountYesterday: json['transaction_count_yesterday'] as int,
        revenueToday: (json['revenue_today'] as num).toDouble(),
        revenueYesterday: (json['revenue_yesterday'] as num).toDouble(),
        expenseToday: (json['expense_today'] as num?)?.toDouble() ?? 0,
        expenseYesterday: (json['expense_yesterday'] as num?)?.toDouble() ?? 0,
      );

  final int transactionCountToday;
  final int transactionCountYesterday;
  final double revenueToday;
  final double revenueYesterday;
  final double expenseToday;
  final double expenseYesterday;

  int get transactionDelta => transactionCountToday - transactionCountYesterday;

  double? get revenuePercentDelta => revenueYesterday <= 0 ? null : (revenueToday - revenueYesterday) / revenueYesterday * 100;

  double? get expensePercentDelta => expenseYesterday <= 0 ? null : (expenseToday - expenseYesterday) / expenseYesterday * 100;
}

class OwnerDashboard {
  const OwnerDashboard({
    required this.period,
    required this.deltaLabel,
    required this.totalRevenue,
    required this.revenueDeltaPercent,
    required this.totalTransactions,
    required this.transactionDelta,
    required this.totalItemsSold,
    required this.itemsDelta,
    required this.avgPerTransaction,
    required this.chart,
  });

  factory OwnerDashboard.fromJson(Map<String, dynamic> json) => OwnerDashboard(
        period: json['period'] as String,
        deltaLabel: json['delta_label'] as String,
        totalRevenue: (json['total_revenue'] as num).toDouble(),
        revenueDeltaPercent: (json['revenue_delta_percent'] as num?)?.toDouble(),
        totalTransactions: json['total_transactions'] as int,
        transactionDelta: json['transaction_delta'] as int,
        totalItemsSold: json['total_items_sold'] as int,
        itemsDelta: json['items_delta'] as int,
        avgPerTransaction: (json['avg_per_transaction'] as num).toDouble(),
        chart: (json['chart'] as List).map((e) => SalesPoint.fromJson(e as Map<String, dynamic>)).toList(),
      );

  final String period;
  final String deltaLabel;
  final double totalRevenue;
  final double? revenueDeltaPercent;
  final int totalTransactions;
  final int transactionDelta;
  final int totalItemsSold;
  final int itemsDelta;
  final double avgPerTransaction;
  final List<SalesPoint> chart;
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
