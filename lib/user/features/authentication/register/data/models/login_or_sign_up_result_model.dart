import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';

class LoginOrSignUpResultModel extends LoginOrSignUpResultEntity {
  static const String accessTokenEndPoint = "idToken";
  static const String refreshTokenEndPoint = "refreshToken";
  static const String createdIdEndPoint = "localId";

  const LoginOrSignUpResultModel({
    required super.accessToken,
    required super.refreshToken,
    required super.createdId,
    super.imageUrl,
  });

  factory LoginOrSignUpResultModel.fromJson(Map<String, dynamic> json) {
    return LoginOrSignUpResultModel(
      accessToken: json[accessTokenEndPoint],
      refreshToken: json[refreshTokenEndPoint],
      createdId: json[createdIdEndPoint],
    );
  }

  LoginOrSignUpResultEntity toEntity() {
    return LoginOrSignUpResultEntity(
      accessToken: accessToken,
      refreshToken: refreshToken,
      createdId: createdId,
    );
  }
}
