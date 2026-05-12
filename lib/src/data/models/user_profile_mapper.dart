import '../../domain/entities/user_profile.dart';
import 'mapper_utils.dart';

class UserProfileMapper {
  static UserProfile fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: readString(json['id']),
      email: readString(json['email']),
      firstName: readString(json['firstName']),
      lastName: readString(json['lastName']),
      phone: readString(json['phone']),
      city: readString(json['city']),
      role: readString(json['role']),
      emailVerified: readBool(json['emailVerified']),
      profileCompleted: readBool(json['profileCompleted']),
    );
  }
}
