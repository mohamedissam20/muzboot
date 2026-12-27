import 'package:shopping/user/core/utils/json_value_reader.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_model.dart';
import 'package:shopping/user/core/entities_and_models/session/session_entity.dart';

class SessionModel {
  static const String accessTokenEndPoint = 'access_token';
  static const String tokenTypeEndPoint = 'token_type';
  static const String expiresInEndPoint = 'expires_in';
  static const String expiresAtEndPoint = 'expires_at';
  static const String refreshTokenEndPoint = 'refresh_token';
  static const String userEndPoint = 'user';

  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final int? expiresAt;
  final String refreshToken;
  final AuthenticationUserModel user;

  const SessionModel({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.expiresAt,
    required this.refreshToken,
    required this.user,
  });

  factory SessionModel.fromJson(Map<String, dynamic> json) {
    final int expiresIn = JsonValueReader.requiredInt(json, expiresInEndPoint);

    if (expiresIn <= 0) {
      throw const FormatException(
        'Authentication response has an invalid session structure',
      );
    }

    return SessionModel(
      accessToken: JsonValueReader.requiredString(json, accessTokenEndPoint),
      tokenType: JsonValueReader.requiredString(json, tokenTypeEndPoint),
      expiresIn: expiresIn,
      expiresAt: JsonValueReader.optionalInt(json, expiresAtEndPoint),
      refreshToken: JsonValueReader.requiredString(json, refreshTokenEndPoint),
      user: AuthenticationUserModel.fromJson(JsonValueReader.requiredMap(json, userEndPoint)),
    );
  }

  SessionEntity toEntity() {
    return SessionEntity(
      accessToken: accessToken,
      tokenType: tokenType,
      expiresIn: expiresIn,
      expiresAt: expiresAt,
      refreshToken: refreshToken,
      user: user.toEntity(),
    );
  }

}
