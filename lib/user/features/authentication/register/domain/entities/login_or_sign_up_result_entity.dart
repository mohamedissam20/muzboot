class LoginOrSignUpResultEntity{
  final String accessToken;
  final String refreshToken;
  final String createdId;

  const LoginOrSignUpResultEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.createdId,
  });
}