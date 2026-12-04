import '../../domain/entities/create_account_result_entity.dart';

class CreateAccountResultModel {
  static const String accessTokenEndPoint = 'idToken';
  static const String refreshTokenEndPoint = 'refreshToken';
  static const String createdIdEndPoint = 'localId';

  final String accessToken;
  final String refreshToken;
  final String createdId;

  const CreateAccountResultModel({
    required this.accessToken,
    required this.refreshToken,
    required this.createdId,
  });

  factory CreateAccountResultModel.fromJson(Map<String, dynamic> json) {
    return CreateAccountResultModel(
      accessToken: requiredString(json, accessTokenEndPoint),
      refreshToken: requiredString(json, refreshTokenEndPoint),
      createdId: requiredString(json, createdIdEndPoint),
    );
  }

  static String requiredString(Map<String, dynamic> json, String key) {
    final dynamic value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Firebase response is missing $key');
    }
    return value.trim();
  }

  CreateAccountResultEntity toEntity({String? imageUrl}) {
    return CreateAccountResultEntity(
      accessToken: accessToken,
      refreshToken: refreshToken,
      createdId: createdId,
      imageUrl: imageUrl,
    );
  }
}
