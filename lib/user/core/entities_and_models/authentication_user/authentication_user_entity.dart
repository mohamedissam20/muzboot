import 'package:equatable/equatable.dart';
import 'package:shopping/user/core/entities_and_models/authentication_user/remote_preferences_entity.dart';

class AuthenticationUserEntity extends Equatable {
  final String id;
  final String? email;
  final String? emailConfirmedAt;
  final String? phone;
  final String? phoneConfirmedAt;
  final bool isAnonymous;
  final RemotePreferencesEntity remotePreferences;
  final String? registrationAttemptId;

  const AuthenticationUserEntity({
    required this.id,
    this.email,
    this.emailConfirmedAt,
    this.phone,
    this.phoneConfirmedAt,
    this.isAnonymous = false,
    this.remotePreferences = const RemotePreferencesEntity(),
    this.registrationAttemptId,
  });

  AuthenticationUserEntity copyWith({
    RemotePreferencesEntity? remotePreferences,
  }) {
    return AuthenticationUserEntity(
      id: id,
      email: email,
      emailConfirmedAt: emailConfirmedAt,
      phone: phone,
      phoneConfirmedAt: phoneConfirmedAt,
      isAnonymous: isAnonymous,
      remotePreferences: remotePreferences ?? this.remotePreferences,
      registrationAttemptId: registrationAttemptId,
    );
  }

  @override
  List<Object?> get props => [
    id,
    email,
    emailConfirmedAt,
    phone,
    phoneConfirmedAt,
    isAnonymous,
    remotePreferences,
    registrationAttemptId,
  ];
}
