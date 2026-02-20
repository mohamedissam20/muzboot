class RefreshTokenResultEntity{
  final String accessToken;
  final String userId;

  const RefreshTokenResultEntity({
    required this.accessToken,
    required this.userId,
  });
}