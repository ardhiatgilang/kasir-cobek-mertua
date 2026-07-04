import '../../../core/network/api_client.dart';
import '../domain/cash_shift.dart';

class ShiftRepository {
  ShiftRepository(this._api);

  final ApiClient _api;

  Future<CashShift?> current() async {
    final response = await _api.get('/shifts/current');
    final data = response['data'];
    if (data == null) return null;
    return CashShift.fromJson(data as Map<String, dynamic>);
  }

  Future<CashShift> open({required double openingBalance, String? note}) async {
    final response = await _api.post('/shifts/open', data: {
      'opening_balance': openingBalance,
      if (note != null && note.isNotEmpty) 'opening_note': note,
    });
    return CashShift.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<CashShift> close(int shiftId, {required double closingBalanceActual, String? note}) async {
    final response = await _api.post('/shifts/$shiftId/close', data: {
      'closing_balance_actual': closingBalanceActual,
      if (note != null && note.isNotEmpty) 'closing_note': note,
    });
    return CashShift.fromJson(response['data'] as Map<String, dynamic>);
  }
}
