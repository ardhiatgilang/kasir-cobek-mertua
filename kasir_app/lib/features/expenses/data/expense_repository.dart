import '../../../core/network/api_client.dart';
import '../domain/expense.dart';

class ExpenseRepository {
  ExpenseRepository(this._api);

  final ApiClient _api;

  Future<List<Expense>> list({DateTime? dateFrom, DateTime? dateTo}) async {
    final response = await _api.get('/expenses', query: {
      if (dateFrom != null) 'date_from': _dateOnly(dateFrom),
      if (dateTo != null) 'date_to': _dateOnly(dateTo),
    });
    final list = response['data'] as List;
    return list.map((e) => Expense.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<Expense> create({
    required String description,
    required double amount,
    required DateTime expenseDate,
  }) async {
    final response = await _api.post('/expenses', data: {
      'description': description,
      'amount': amount,
      'expense_date': _dateOnly(expenseDate),
    });
    return Expense.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<void> delete(int id) => _api.delete('/expenses/$id');

  String _dateOnly(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
