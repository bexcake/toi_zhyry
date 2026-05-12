import '../entities/user_profile.dart';

abstract class ProfileRepository {
  Future<UserProfile> getMyProfile();

  Future<UserProfile> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
  });
}
