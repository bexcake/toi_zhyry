class AdminUserItem {
  const AdminUserItem({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.city,
    required this.role,
    required this.emailVerified,
    required this.isActive,
    required this.lastLogin,
    required this.createdAt,
    required this.updatedAt,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String city;
  final String role;
  final bool emailVerified;
  final bool isActive;
  final DateTime? lastLogin;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  String get fullName =>
      [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();
}
