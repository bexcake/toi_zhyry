import '../../core/network/api_client.dart';
import '../../core/utils/phone_utils.dart';
import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/profile_repository.dart';
import '../models/user_profile_mapper.dart';

class ProfileRepositoryImpl implements ProfileRepository {
  const ProfileRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<UserProfile> getMyProfile() async {
    final data =
        await _client.getJson('/api/v1/users/me', authMode: AuthMode.required)
            as Map<String, dynamic>;
    return UserProfileMapper.fromJson(data);
  }

  @override
  Future<UserProfile> updateProfile({
    required String firstName,
    required String lastName,
    required String phone,
    required String city,
  }) async {
    final data =
        await _client.putJson(
              '/api/v1/users/me',
              authMode: AuthMode.required,
              body: {
                'firstName': firstName.trim(),
                'lastName': lastName.trim(),
                'phone': normalizeKzPhone(phone),
                'city': city.trim(),
              },
            )
            as Map<String, dynamic>;
    return UserProfileMapper.fromJson(data);
  }
}
