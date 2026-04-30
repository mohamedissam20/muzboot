import 'package:shopping/user/features/authentication/remind_me/domain/entities/refresh_token_result_entity.dart';

class RefreshTokenResultModel extends RefreshTokenResultEntity {
  static const String accessTokenEndPoint = "access_token";
  static const String userIdEndPoint = "user_id";

  const RefreshTokenResultModel({
    required super.accessToken,
    required super.userId,
  });

  factory RefreshTokenResultModel.fromJson(Map<String, dynamic> json) {
    return RefreshTokenResultModel(
      accessToken: json[accessTokenEndPoint],
      userId: json[userIdEndPoint],
    );
  }

  RefreshTokenResultEntity toEntity() {
    return RefreshTokenResultEntity(accessToken: accessToken, userId: userId);
  }
}
