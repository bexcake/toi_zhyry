import '../../domain/entities/admin_user_item.dart';
import '../../domain/entities/user_statistics.dart';
import 'mapper_utils.dart';

class AdminUserMapper {
  static AdminUserItem fromJson(Map<String, dynamic> json) {
    return AdminUserItem(
      id: readString(json['id']),
      email: readString(json['email']),
      firstName: readString(json['firstName']),
      lastName: readString(json['lastName']),
      phone: readString(json['phone']),
      city: readString(json['city']),
      role: readString(json['role']),
      emailVerified: readBool(json['emailVerified']),
      isActive: readBool(json['isActive']),
      lastLogin: readDateTime(json['lastLogin']),
      createdAt: readDateTime(json['createdAt']),
      updatedAt: readDateTime(json['updatedAt']),
    );
  }
}

class UserStatisticsMapper {
  static UserStatistics fromJson(Map<String, dynamic> json) {
    return UserStatistics(
      totalUsers: readInt(json['totalUsers']),
      userRoleCount: readInt(json['userRoleCount']),
      partnerRoleCount: readInt(json['partnerRoleCount']),
      adminRoleCount: readInt(json['adminRoleCount']),
      verifiedEmailCount: readInt(json['verifiedEmailCount']),
      unverifiedEmailCount: readInt(json['unverifiedEmailCount']),
      activeUsersCount: readInt(json['activeUsersCount']),
      inactiveUsersCount: readInt(json['inactiveUsersCount']),
    );
  }
}
