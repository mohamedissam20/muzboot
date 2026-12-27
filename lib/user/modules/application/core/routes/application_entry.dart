import 'package:shopping/user/core/entities_and_models/authentication_user/authentication_user_entity.dart';

sealed class ApplicationEntry {
  final bool animateIncomingPage;

  const ApplicationEntry({this.animateIncomingPage = false});

  factory ApplicationEntry.forUser(AuthenticationUserEntity user, {bool animateIncomingPage = false}) {
    return user.isAnonymous
        ? GuestApplicationEntry(animateIncomingPage: animateIncomingPage)
        : AuthenticatedApplicationEntry(user: user, animateIncomingPage: animateIncomingPage);
  }
}

final class GuestApplicationEntry extends ApplicationEntry {
  const GuestApplicationEntry({super.animateIncomingPage});
}

final class AuthenticatedApplicationEntry extends ApplicationEntry {
  final AuthenticationUserEntity user;

  const AuthenticatedApplicationEntry({required this.user, super.animateIncomingPage});
}

final class SessionRecoveryApplicationEntry extends ApplicationEntry {
  const SessionRecoveryApplicationEntry({super.animateIncomingPage});
}
