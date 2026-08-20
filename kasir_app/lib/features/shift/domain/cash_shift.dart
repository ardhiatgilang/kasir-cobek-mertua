class CashShift {
  const CashShift({
    required this.id,
    required this.openingBalance,
    required this.openedAt,
    required this.status,
    this.closingBalanceSystem,
    this.closingBalanceActual,
    this.closingDifference,
    this.closedAt,    
  });

  factory CashShift.fromJson(Map<String, dynamic> json) => CashShift(
        id: json['id'] as int,
        openingBalance: (json['opening_balance'] as num).toDouble(),
        openedAt: DateTime.parse(json['opened_at'] as String),
        status: json['status'] as String,
        closingBalanceSystem: (json['closing_balance_system'] as num?)?.toDouble(),
        closingBalanceActual: (json['closing_balance_actual'] as num?)?.toDouble(),
        closingDifference: (json['closing_difference'] as num?)?.toDouble(),
        closedAt: json['closed_at'] != null ? DateTime.parse(json['closed_at'] as String) : null,
      );

  final int id;
  final double openingBalance;
  final DateTime openedAt;
  final String status;
  final double? closingBalanceSystem;
  final double? closingBalanceActual;
  final double? closingDifference;
  final DateTime? closedAt;

  bool get isOpen => status == 'open';
  
}





