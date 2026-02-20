class LoginOrSignUpResultEntity{
  final String accessToken;
  final String refreshToken;
  final String userId;

  const LoginOrSignUpResultEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.userId,
  });
}