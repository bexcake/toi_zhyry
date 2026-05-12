import '../../core/network/api_client.dart';
import '../../core/utils/phone_utils.dart';
import '../../domain/entities/auth_tokens.dart';
import '../../domain/repositories/auth_repository.dart';
import '../models/auth_tokens_mapper.dart';

class AuthRepositoryImpl implements AuthRepository {
  const AuthRepositoryImpl(this._client);

  final ApiClient _client;

  @override
  Future<AuthTokens> login({
    required String email,
    required String password,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/auth/login',
              body: {'email': email.trim(), 'password': password},
            )
            as Map<String, dynamic>;
    final tokens = AuthTokensMapper.fromJson(data);
    await _client.updateTokens(tokens);
    return tokens;
  }

  @override
  Future<String> register({
    required String firstName,
    required String lastName,
    required String city,
    required String phone,
    required String email,
    required String password,
  }) async {
    final data =
        await _client.postJson(
              '/api/v1/auth/register',
              body: {
                'firstName': firstName.trim(),
                'lastName': lastName.trim(),
                'city': city.trim(),
                'phone': normalizeKzPhone(phone),
                'email': email.trim(),
                'password': password,
              },
            )
            as Map<String, dynamic>;
    final message = data['message']?.toString().trim() ?? '';
    return message.isNotEmpty
        ? message
        : 'Регистрация завершена. Подтвердите email.';
  }

  @override
  Future<void> logout() async {
    try {
      await _client.postJson(
        '/api/v1/auth/logout',
        authMode: AuthMode.optional,
      );
    } finally {
      await _client.updateTokens(null);
    }
  }
}
