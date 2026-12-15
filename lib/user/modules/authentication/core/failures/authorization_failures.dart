import 'package:shopping/user/core/failures/failure.dart';

abstract class AuthorizationFailure extends Failure {
  const AuthorizationFailure({
    required super.message,
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class InsufficientRoleFailure extends AuthorizationFailure {
  const InsufficientRoleFailure({
    super.message = 'You do not have permission to perform this action',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class AccessDeniedFailure extends AuthorizationFailure {
  const AccessDeniedFailure({
    super.message = 'You do not have access to this resource',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class ForbiddenFailure extends AuthorizationFailure {
  const ForbiddenFailure({
    super.message = 'Access to this resource is forbidden',
    super.code = '403',
    required super.rawError,
    required super.stackTrace,
  });
}
