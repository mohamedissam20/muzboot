class RefreshTokenResultEntity {
  final String accessToken;
  final String userId;
  final String? refreshToken;

  const RefreshTokenResultEntity({
    required this.accessToken,
    required this.userId,
    this.refreshToken,
  });
}
