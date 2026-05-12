import '../entities/user_profile.dart';
import '../repositories/profile_repository.dart';

class ProfileUseCases {
  const ProfileUseCases(this.repository);

  final ProfileRepository repository;

  Future<UserProfile> getMyProfile() => repository.getMyProfile();

  Future<UserProfile> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
  }) {
    return repository.updateProfile(
      firstName: firstName,
      lastName: lastName,
      phone: phone,
      city: city,
    );
  }
}
