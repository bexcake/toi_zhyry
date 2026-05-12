class UserProfile {
  const UserProfile({
    required this.id,
    required this.email,
    required this.firstName,
    required this.lastName,
    required this.phone,
    required this.city,
    required this.role,
    required this.emailVerified,
    required this.profileCompleted,
  });

  final String id;
  final String email;
  final String firstName;
  final String lastName;
  final String phone;
  final String city;
  final String role;
  final bool emailVerified;
  final bool profileCompleted;

  String get fullName =>
      [firstName, lastName].where((part) => part.isNotEmpty).join(' ').trim();

  String get initials {
    final source = fullName.isNotEmpty ? fullName : email;
    final parts = source.split(' ').where((part) => part.isNotEmpty).toList();
    if (parts.length >= 2) {
      return '${parts.first[0]}${parts[1][0]}'.toUpperCase();
    }
    return source.substring(0, source.length >= 2 ? 2 : 1).toUpperCase();
  }
}
