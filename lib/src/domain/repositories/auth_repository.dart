import '../entities/auth_tokens.dart';

abstract class AuthRepository {
  Future<String> register({
    required String firstName,
    required String lastName,
    required String city,
    required String phone,
    required String email,
    required String password,
  });

  Future<AuthTokens> login({required String email, required String password});

  Future<void> logout();
}
