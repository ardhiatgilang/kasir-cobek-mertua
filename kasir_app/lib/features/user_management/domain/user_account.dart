class UserAccount {
  const UserAccount({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    required this.isActive,
    this.phone,
  });

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as int,
        name: json['name'] as String,
        username: json['username'] as String,
        role: json['role'] as String,
        isActive: json['is_active'] as bool,
        phone: json['phone'] as String?,
      );

  final int id;
  final String name;
  final String username;
  final String role;
  final bool isActive;
  final String? phone;

  bool get isOwner => role == 'owner';
}
