import '../../../core/network/api_client.dart';
import '../domain/branch_profile.dart';

class BranchRepository {
  BranchRepository(this._api);

  final ApiClient _api;

  Future<BranchProfile?> current() async {
    final response = await _api.get('/branches/current');
    final data = response['data'];
    return data == null ? null : BranchProfile.fromJson(data as Map<String, dynamic>);
  }

  Future<BranchProfile> update(
    int id, {
    required String name,
    String? address,
    String? phone,
  }) async {
    final response = await _api.put('/branches/$id', data: {
      'name': name,
      if (address != null) 'address': address,
      if (phone != null) 'phone': phone,
    });
    return BranchProfile.fromJson(response['data'] as Map<String, dynamic>);
  }
}
