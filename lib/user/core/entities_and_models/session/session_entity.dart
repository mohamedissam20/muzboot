import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

class SessionEntity extends Equatable {
  final String accessToken;
  final String tokenType;
  final int expiresIn;
  final int? expiresAt;
  final String refreshToken;
  final AuthenticationUserEntity user;

  const SessionEntity({
    required this.accessToken,
    required this.tokenType,
    required this.expiresIn,
    this.expiresAt,
    required this.refreshToken,
    required this.user,
  });

  @override
  List<Object?> get props => [
    accessToken,
    tokenType,
    expiresIn,
    expiresAt,
    refreshToken,
    user,
  ];
}
