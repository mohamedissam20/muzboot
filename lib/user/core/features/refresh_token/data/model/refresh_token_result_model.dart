import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';

class RefreshTokenResultModel extends RefreshTokenResultEntity {
  static const String accessTokenEndPoint = "access_token";
  static const String userIdEndPoint = "user_id";
  static const String refreshTokenEndPoint = "refresh_token";

  const RefreshTokenResultModel({
    required super.accessToken,
    required super.userId,
    super.refreshToken,
  });

  factory RefreshTokenResultModel.fromJson(Map<String, dynamic> json) {
    return RefreshTokenResultModel(
      accessToken: json[accessTokenEndPoint],
      userId: json[userIdEndPoint],
      refreshToken: json[refreshTokenEndPoint],
    );
  }

  RefreshTokenResultEntity toEntity() {
    return RefreshTokenResultEntity(
      accessToken: accessToken,
      userId: userId,
      refreshToken: refreshToken,
    );
  }
}
