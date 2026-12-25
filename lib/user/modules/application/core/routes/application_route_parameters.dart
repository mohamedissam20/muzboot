import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';
import 'package:shopping/user/core/entities_and_models/user_profile_entity.dart';

class ApplicationRouteParameters {
  final UserProfileEntity? userProfileEntity;
  final bool guestMode;

  const ApplicationRouteParameters({
    required this.userProfileEntity,
    required this.guestMode,
  });

  const ApplicationRouteParameters.guest()
    : userProfileEntity = null,
      guestMode = true;

  factory ApplicationRouteParameters.fromAuthenticationUserEntity({
    required AuthenticationUserEntity authenticationUserEntity,
  }) {
    return ApplicationRouteParameters(
      userProfileEntity: UserProfileEntity.fromAuthenticationUserEntity(
        authenticationUserEntity: authenticationUserEntity,
      ),
      guestMode: authenticationUserEntity.isAnonymous,
    );
  }

  static ApplicationRouteParameters? tryFromExtra(Object? extra) {
    if (extra is ApplicationRouteParameters) {
      return extra;
    }

    if (extra is UserProfileEntity) {
      return ApplicationRouteParameters(
        userProfileEntity: extra,
        guestMode: extra.authenticationUserEntity.isAnonymous,
      );
    }

    if (extra is AuthenticationUserEntity) {
      return ApplicationRouteParameters.fromAuthenticationUserEntity(
        authenticationUserEntity: extra,
      );
    }

    if (extra == true) {
      return const ApplicationRouteParameters.guest();
    }

    return null;
  }
}
