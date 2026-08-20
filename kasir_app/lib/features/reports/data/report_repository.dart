import '../../../core/network/api_client.dart';
import '../domain/report_models.dart';

class ReportRepository {
  ReportRepository(this._api);

  final ApiClient _api;

  Future<DashboardSummary> dashboardSummary() async {
    final response = await _api.get('/reports/dashboard-summary');
    return DashboardSummary.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<OwnerDashboard> ownerDashboard({String period = 'today', DateTime? date}) async {
    final response = await _api.get('/reports/owner-dashboard', query: {
      'period': period,
      if (date != null) 'date': date.toIso8601String().split('T').first,
    });
    return OwnerDashboard.fromJson(response['data'] as Map<String, dynamic>);
  }

  Future<List<SalesPoint>> sales({DateTime? from, DateTime? to, String groupBy = 'day'}) async {
    final response = await _api.get('/reports/sales', query: _range(from, to, {'group_by': groupBy}));
    return (response['data'] as List).map((e) => SalesPoint.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<BestSeller>> bestSellers({DateTime? from, DateTime? to, int limit = 10}) async {
    final response = await _api.get('/reports/best-sellers', query: _range(from, to, {'limit': limit}));
    return (response['data'] as List).map((e) => BestSeller.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ChannelBreakdown>> byChannel({DateTime? from, DateTime? to}) async {
    final response = await _api.get('/reports/by-channel', query: _range(from, to));
    return (response['data'] as List).map((e) => ChannelBreakdown.fromJson(e as Map<String, dynamic>)).toList();
  }

  Future<List<ShiftReportEntry>> shifts({DateTime? from, DateTime? to}) async {
    final response = await _api.get('/reports/shifts', query: _range(from, to));
    return (response['data'] as List).map((e) => ShiftReportEntry.fromJson(e as Map<String, dynamic>)).toList();
  }

  Map<String, dynamic> _range(DateTime? from, DateTime? to, [Map<String, dynamic>? extra]) => {
        if (from != null) 'date_from': from.toIso8601String().split('T').first,
        if (to != null) 'date_to': to.toIso8601String().split('T').first,
        ...?extra,
      };
}
