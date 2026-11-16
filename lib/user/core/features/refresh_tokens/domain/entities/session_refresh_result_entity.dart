import 'package:equatable/equatable.dart';

class SessionRefreshResultEntity extends Equatable {
  final String accessToken;
  final String userId;
  final String? refreshToken;

  const SessionRefreshResultEntity({
    required this.accessToken,
    required this.userId,
    this.refreshToken,
  });

  @override
  List<Object?> get props => [accessToken, userId, refreshToken];
}
