import 'http_status_failure.dart';

class ServerFailure extends HttpStatusFailure {
  const ServerFailure({
    super.message = 'The server could not complete the request',
    super.code = '500',
    required super.rawError,
    required super.stackTrace,
  });
}

class HttpNotImplementedFailure extends ServerFailure {
  const HttpNotImplementedFailure({
    super.message = 'The server does not support this operation',
    super.code = '501',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServiceUnavailableFailure extends ServerFailure {
  const ServiceUnavailableFailure({
    super.message = 'The service is temporarily unavailable',
    super.code = '503',
    required super.rawError,
    required super.stackTrace,
  });
}

class HttpVersionNotSupportedFailure extends ServerFailure {
  const HttpVersionNotSupportedFailure({
    super.message = 'The HTTP version is not supported',
    super.code = '505',
    required super.rawError,
    required super.stackTrace,
  });
}

class VariantAlsoNegotiatesFailure extends ServerFailure {
  const VariantAlsoNegotiatesFailure({
    super.message = 'The server could not negotiate a response variant',
    super.code = '506',
    required super.rawError,
    required super.stackTrace,
  });
}

class InsufficientStorageFailure extends ServerFailure {
  const InsufficientStorageFailure({
    super.message =
        'The server does not have enough storage to complete the request',
    super.code = '507',
    required super.rawError,
    required super.stackTrace,
  });
}

class LoopDetectedFailure extends ServerFailure {
  const LoopDetectedFailure({
    super.message = 'The server detected an infinite request loop',
    super.code = '508',
    required super.rawError,
    required super.stackTrace,
  });
}

class BandwidthLimitExceededFailure extends ServerFailure {
  const BandwidthLimitExceededFailure({
    super.message = 'The server bandwidth limit was exceeded',
    super.code = '509',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotExtendedFailure extends ServerFailure {
  const NotExtendedFailure({
    super.message = 'The request requires an unsupported extension',
    super.code = '510',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkAuthenticationRequiredFailure extends ServerFailure {
  const NetworkAuthenticationRequiredFailure({
    super.message = 'Network authentication is required',
    super.code = '511',
    required super.rawError,
    required super.stackTrace,
  });
}
