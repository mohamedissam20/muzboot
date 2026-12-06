import 'package:shopping/user/features/authentication/data/models/authentication_user_model.dart';
import 'package:shopping/user/features/authentication/domain/entities/session_entity.dart';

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
    final Object? expiresIn = json[expiresInEndPoint];
    final Object? expiresAt = json[expiresAtEndPoint];
    final Object? user = json[userEndPoint];

    if (expiresIn is! num ||
        expiresIn <= 0 ||
        (expiresAt != null && expiresAt is! num) ||
        user is! Map) {
      throw const FormatException(
        'Authentication response has an invalid session structure',
      );
    }

    return SessionModel(
      accessToken: requiredString(json, accessTokenEndPoint),
      tokenType: requiredString(json, tokenTypeEndPoint),
      expiresIn: expiresIn.toInt(),
      expiresAt: (expiresAt as num?)?.toInt(),
      refreshToken: requiredString(json, refreshTokenEndPoint),
      user: AuthenticationUserModel.fromJson(Map<String, dynamic>.from(user)),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      accessTokenEndPoint: accessToken,
      tokenTypeEndPoint: tokenType,
      expiresInEndPoint: expiresIn,
      expiresAtEndPoint: expiresAt,
      refreshTokenEndPoint: refreshToken,
      userEndPoint: user.toJson(),
    };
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

  static String requiredString(Map<String, dynamic> json, String key) {
    final Object? value = json[key];
    if (value is! String || value.trim().isEmpty) {
      throw FormatException('Authentication response is missing $key');
    }
    return value.trim();
  }
}
