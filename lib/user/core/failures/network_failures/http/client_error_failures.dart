import 'http_status_failure.dart';

class BadRequestFailure extends HttpStatusFailure {
  const BadRequestFailure({
    super.message = 'The request is invalid',
    super.code = '400',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthorizedFailure extends HttpStatusFailure {
  const UnauthorizedFailure({
    super.message = 'Authentication is required to access this resource',
    super.code = '401',
    required super.rawError,
    required super.stackTrace,
  });
}

class PaymentRequiredFailure extends HttpStatusFailure {
  const PaymentRequiredFailure({
    super.message = 'Payment is required to access this resource',
    super.code = '402',
    required super.rawError,
    required super.stackTrace,
  });
}

class ForbiddenFailure extends HttpStatusFailure {
  const ForbiddenFailure({
    super.message = 'Access to this resource is forbidden',
    super.code = '403',
    required super.rawError,
    required super.stackTrace,
  });
}

class MethodNotAllowedFailure extends HttpStatusFailure {
  const MethodNotAllowedFailure({
    super.message = 'This request method is not allowed',
    super.code = '405',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotAcceptableFailure extends HttpStatusFailure {
  const NotAcceptableFailure({
    super.message = 'The server cannot provide an acceptable response',
    super.code = '406',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProxyAuthenticationRequiredFailure extends HttpStatusFailure {
  const ProxyAuthenticationRequiredFailure({
    super.message = 'Proxy authentication is required',
    super.code = '407',
    required super.rawError,
    required super.stackTrace,
  });
}

class RequestTimeoutFailure extends HttpStatusFailure {
  const RequestTimeoutFailure({
    super.message = 'The server did not receive the request in time',
    super.code = '408',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConflictFailure extends HttpStatusFailure {
  const ConflictFailure({
    super.message = 'The request conflicts with the current resource state',
    super.code = '409',
    required super.rawError,
    required super.stackTrace,
  });
}

class GoneFailure extends HttpStatusFailure {
  const GoneFailure({
    super.message = 'The resource is no longer available',
    super.code = '410',
    required super.rawError,
    required super.stackTrace,
  });
}

class LengthRequiredFailure extends HttpStatusFailure {
  const LengthRequiredFailure({
    super.message = 'The request must include a content length',
    super.code = '411',
    required super.rawError,
    required super.stackTrace,
  });
}

class PreconditionFailedFailure extends HttpStatusFailure {
  const PreconditionFailedFailure({
    super.message = 'A request precondition failed',
    super.code = '412',
    required super.rawError,
    required super.stackTrace,
  });
}

class PayloadTooLargeFailure extends HttpStatusFailure {
  const PayloadTooLargeFailure({
    super.message = 'The request payload is too large',
    super.code = '413',
    required super.rawError,
    required super.stackTrace,
  });
}

class UriTooLongFailure extends HttpStatusFailure {
  const UriTooLongFailure({
    super.message = 'The request address is too long',
    super.code = '414',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedMediaTypeFailure extends HttpStatusFailure {
  const UnsupportedMediaTypeFailure({
    super.message = 'The request media type is not supported',
    super.code = '415',
    required super.rawError,
    required super.stackTrace,
  });
}

class RangeNotSatisfiableFailure extends HttpStatusFailure {
  const RangeNotSatisfiableFailure({
    super.message = 'The requested range cannot be served',
    super.code = '416',
    required super.rawError,
    required super.stackTrace,
  });
}

class ExpectationFailedFailure extends HttpStatusFailure {
  const ExpectationFailedFailure({
    super.message = 'The request expectation could not be met',
    super.code = '417',
    required super.rawError,
    required super.stackTrace,
  });
}

class MisdirectedRequestFailure extends HttpStatusFailure {
  const MisdirectedRequestFailure({
    super.message = 'The request was sent to the wrong server',
    super.code = '421',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnprocessableEntityFailure extends HttpStatusFailure {
  const UnprocessableEntityFailure({
    super.message = 'The request could not be processed',
    super.code = '422',
    required super.rawError,
    required super.stackTrace,
  });
}

class LockedFailure extends HttpStatusFailure {
  const LockedFailure({
    super.message = 'The resource is locked',
    super.code = '423',
    required super.rawError,
    required super.stackTrace,
  });
}

class FailedDependencyFailure extends HttpStatusFailure {
  const FailedDependencyFailure({
    super.message = 'A dependent request failed',
    super.code = '424',
    required super.rawError,
    required super.stackTrace,
  });
}

class TooEarlyFailure extends HttpStatusFailure {
  const TooEarlyFailure({
    super.message = 'The request was rejected because it may be replayed',
    super.code = '425',
    required super.rawError,
    required super.stackTrace,
  });
}

class UpgradeRequiredFailure extends HttpStatusFailure {
  const UpgradeRequiredFailure({
    super.message = 'The request requires a protocol upgrade',
    super.code = '426',
    required super.rawError,
    required super.stackTrace,
  });
}

class PreconditionRequiredFailure extends HttpStatusFailure {
  const PreconditionRequiredFailure({
    super.message = 'The request must include a precondition',
    super.code = '428',
    required super.rawError,
    required super.stackTrace,
  });
}

class TooManyRequestsFailure extends HttpStatusFailure {
  const TooManyRequestsFailure({
    super.message = 'Too many requests. Try again later',
    super.code = '429',
    required super.rawError,
    required super.stackTrace,
  });
}

class RequestHeaderFieldsTooLargeFailure extends HttpStatusFailure {
  const RequestHeaderFieldsTooLargeFailure({
    super.message = 'The request headers are too large',
    super.code = '431',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnavailableForLegalReasonsFailure extends HttpStatusFailure {
  const UnavailableForLegalReasonsFailure({
    super.message = 'The resource is unavailable for legal reasons',
    super.code = '451',
    required super.rawError,
    required super.stackTrace,
  });
}

class ClientClosedRequestFailure extends HttpStatusFailure {
  const ClientClosedRequestFailure({
    super.message = 'The client closed the request',
    super.code = '499',
    required super.rawError,
    required super.stackTrace,
  });
}
