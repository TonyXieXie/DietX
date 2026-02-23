class AuthState {
  const AuthState({
    required this.userId,
    required this.accessToken,
  });

  final String userId;
  final String accessToken;
}
