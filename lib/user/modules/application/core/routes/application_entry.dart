import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';

sealed class ApplicationEntry {
  const ApplicationEntry();

  factory ApplicationEntry.forUser(AuthenticationUserEntity user) {
    return user.isAnonymous
        ? const GuestApplicationEntry()
        : AuthenticatedApplicationEntry(user: user);
  }
}

final class GuestApplicationEntry extends ApplicationEntry {
  const GuestApplicationEntry();
}

final class AuthenticatedApplicationEntry extends ApplicationEntry {
  final AuthenticationUserEntity user;

  const AuthenticatedApplicationEntry({required this.user});
}

final class SessionRecoveryApplicationEntry extends ApplicationEntry {
  const SessionRecoveryApplicationEntry();
}
