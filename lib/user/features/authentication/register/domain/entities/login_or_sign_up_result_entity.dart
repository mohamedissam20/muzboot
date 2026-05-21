class LoginOrSignUpResultEntity{
  final String accessToken;
  final String refreshToken;
  final String createdId;
  final String? imageUrl;

  const LoginOrSignUpResultEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.createdId,
    this.imageUrl,
  
  });
}