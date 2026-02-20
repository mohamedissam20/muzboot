import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';

class LoginOrSignUpResultModel extends LoginOrSignUpResultEntity{

  static const String accessTokenEndPoint = "idToken";
  static const String refreshTokenEndPoint = "refreshToken";
  static const String userIdEndPoint = "localId";

  const LoginOrSignUpResultModel({
    required super.accessToken,
    required super.refreshToken,
    required super.userId,
  });

  factory LoginOrSignUpResultModel.fromJson(Map<String,dynamic> json){
    return LoginOrSignUpResultModel(
      accessToken: json[accessTokenEndPoint],
      refreshToken: json[refreshTokenEndPoint],
      userId: json[userIdEndPoint],
    );
  }
}