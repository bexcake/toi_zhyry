class AuthTokens {
  const AuthTokens({
    required this.token,
    required this.refreshToken,
    required this.profileCompleted,
  });

  final String token;
  final String refreshToken;
  final bool profileCompleted;
}
