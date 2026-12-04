class CreateBrandAccountResultEntity {
  final String accessToken;
  final String refreshToken;
  final String createdId;
  final String? imageUrl;

  const CreateBrandAccountResultEntity({
    required this.accessToken,
    required this.refreshToken,
    required this.createdId,
    this.imageUrl,
  });
}
