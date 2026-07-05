class AuthSession {
  const AuthSession({required this.token});

  final String token;

  bool get isAuthenticated => token.isNotEmpty;
}
