import '../entities/auth_tokens.dart';
import '../repositories/auth_repository.dart';

class AuthUseCases {
  const AuthUseCases(this.repository);

  final AuthRepository repository;

  Future<String> register({
    required String firstName,
    required String lastName,
    required String city,
    required String phone,
    required String email,
    required String password,
  }) {
    return repository.register(
      firstName: firstName,
      lastName: lastName,
      city: city,
      phone: phone,
      email: email,
      password: password,
    );
  }

  Future<AuthTokens> login({required String email, required String password}) {
    return repository.login(email: email, password: password);
  }

  Future<void> logout() => repository.logout();
}
