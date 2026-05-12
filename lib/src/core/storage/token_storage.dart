import 'package:shared_preferences/shared_preferences.dart';

class StoredTokens {
  const StoredTokens({
    required this.token,
    required this.refreshToken,
    required this.profileCompleted,
  });

  final String token;
  final String refreshToken;
  final bool profileCompleted;
}

class TokenStorage {
  static const _tokenKey = 'auth_token';
  static const _refreshTokenKey = 'refresh_token';
  static const _profileCompletedKey = 'profile_completed';

  Future<StoredTokens?> read() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(_tokenKey);
    final refreshToken = prefs.getString(_refreshTokenKey);
    if (token == null ||
        token.isEmpty ||
        refreshToken == null ||
        refreshToken.isEmpty) {
      return null;
    }
    return StoredTokens(
      token: token,
      refreshToken: refreshToken,
      profileCompleted: prefs.getBool(_profileCompletedKey) ?? false,
    );
  }

  Future<void> write(StoredTokens? tokens) async {
    final prefs = await SharedPreferences.getInstance();
    if (tokens == null) {
      await prefs.remove(_tokenKey);
      await prefs.remove(_refreshTokenKey);
      await prefs.remove(_profileCompletedKey);
      return;
    }
    await prefs.setString(_tokenKey, tokens.token);
    await prefs.setString(_refreshTokenKey, tokens.refreshToken);
    await prefs.setBool(_profileCompletedKey, tokens.profileCompleted);
  }
}
