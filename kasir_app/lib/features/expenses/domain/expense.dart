class Expense {
  const Expense({
    required this.id,
    required this.description,
    required this.amount,
    required this.expenseDate,
    required this.recordedBy,
  });

  factory Expense.fromJson(Map<String, dynamic> json) => Expense(
        id: json['id'] as int,
        description: json['description'] as String,
        amount: (json['amount'] as num).toDouble(),
        expenseDate: DateTime.parse(json['expense_date'] as String),
        recordedBy: json['recorded_by'] as String?,
      );

  final int id;
  final String description;
  final double amount;
  final DateTime expenseDate;
  final String? recordedBy;
}
