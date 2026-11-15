import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';

class SessionRefreshResultModel extends SessionRefreshResultEntity {
  static const String accessTokenEndPoint = 'access_token';
  static const String userIdEndPoint = 'user_id';
  static const String refreshTokenEndPoint = 'refresh_token';

  const SessionRefreshResultModel({
    required super.accessToken,
    required super.userId,
    super.refreshToken,
  });

  factory SessionRefreshResultModel.fromJson(Map<String, dynamic> json) {
    final Object? accessToken = json[accessTokenEndPoint];
    final Object? userId = json[userIdEndPoint];
    final Object? refreshToken = json[refreshTokenEndPoint];
    if (accessToken is! String ||
        accessToken.trim().isEmpty ||
        userId is! String ||
        userId.trim().isEmpty ||
        (refreshToken != null && refreshToken is! String)) {
      throw const FormatException(
        'The refresh-token service returned invalid session values',
      );
    }

    return SessionRefreshResultModel(
      accessToken: accessToken,
      userId: userId,
      refreshToken: refreshToken as String?,
    );
  }

  SessionRefreshResultEntity toEntity() {
    return SessionRefreshResultEntity(
      accessToken: accessToken,
      userId: userId,
      refreshToken: refreshToken,
    );
  }
}
