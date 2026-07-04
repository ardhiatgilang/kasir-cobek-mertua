class User {
  const User({
    required this.id,
    required this.name,
    required this.username,
    required this.role,
    required this.isActive,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'] as int,
        name: json['name'] as String,
        username: json['username'] as String,
        role: json['role'] as String,
        isActive: json['is_active'] as bool,
      );

  final int id;
  final String name;
  final String username;
  final String role;
  final bool isActive;

  bool get isOwner => role == 'owner';
}
