class BranchProfile {
  const BranchProfile({
    required this.id,
    required this.name,
    required this.code,
    required this.address,
    required this.phone,
  });

  factory BranchProfile.fromJson(Map<String, dynamic> json) => BranchProfile(
        id: json['id'] as int,
        name: json['name'] as String,
        code: json['code'] as String?,
        address: json['address'] as String?,
        phone: json['phone'] as String?,
      );

  final int id;
  final String name;
  final String? code;
  final String? address;
  final String? phone;
}
