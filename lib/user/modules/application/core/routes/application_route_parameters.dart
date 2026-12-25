import 'package:shopping/user/core/entities_and_models/authentication_user_entity.dart';

class ApplicationRouteParameters {
  final AuthenticationUserEntity? authenticationUserEntity;

  const ApplicationRouteParameters({required this.authenticationUserEntity});

  const ApplicationRouteParameters.guest() : authenticationUserEntity = null;

  factory ApplicationRouteParameters.fromAuthenticationUserEntity({
    required AuthenticationUserEntity authenticationUserEntity,
  }) {
    return ApplicationRouteParameters(
      authenticationUserEntity: authenticationUserEntity,
    );
  }

  static ApplicationRouteParameters? tryFromExtra(Object? extra) {
    if (extra is ApplicationRouteParameters) {
      return extra;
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
