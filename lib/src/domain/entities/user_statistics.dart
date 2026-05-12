class UserStatistics {
  const UserStatistics({
    required this.totalUsers,
    required this.userRoleCount,
    required this.partnerRoleCount,
    required this.adminRoleCount,
    required this.verifiedEmailCount,
    required this.unverifiedEmailCount,
    required this.activeUsersCount,
    required this.inactiveUsersCount,
  });

  final int totalUsers;
  final int userRoleCount;
  final int partnerRoleCount;
  final int adminRoleCount;
  final int verifiedEmailCount;
  final int unverifiedEmailCount;
  final int activeUsersCount;
  final int inactiveUsersCount;
}
