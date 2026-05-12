import '../../core/storage/token_storage.dart';
import '../../domain/entities/auth_tokens.dart';
import 'mapper_utils.dart';

class AuthTokensMapper {
  static AuthTokens fromJson(Map<String, dynamic> json) {
    return AuthTokens(
      token: readString(json['token']),
      refreshToken: readString(json['refreshToken']),
      profileCompleted: readBool(json['profileCompleted']),
    );
  }

  static StoredTokens toStored(AuthTokens tokens) {
    return StoredTokens(
      token: tokens.token,
      refreshToken: tokens.refreshToken,
      profileCompleted: tokens.profileCompleted,
    );
  }
}
