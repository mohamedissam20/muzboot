class DeleteAccountModel {
  final bool isBrand;
  final String accessToken;
  final String? mainImagePath;
  final String? coverImagePath;
  final String? userImagePath;

  DeleteAccountModel({
    required this.isBrand,
    required this.accessToken,
    this.mainImagePath,
    this.coverImagePath,
    this.userImagePath,
  });
}
