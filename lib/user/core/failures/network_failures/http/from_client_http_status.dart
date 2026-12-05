import '../../failure.dart';
import '../bad_response/bad_response_failures.dart';
import 'client_error_failures.dart';

class FromClientHttpStatus {
  static Failure? fromStatusCode({
    required int statusCode,
    required Object rawError,
    StackTrace? stackTrace,
    String? message,
    required String responseCode,
  }) {
    switch (statusCode) {
      case 400:
        return InvalidArgumentFailure(
          message: message ?? 'The request contains invalid or missing values',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 401:
        return UnauthorizedFailure(
          message:
              message ?? 'Authentication is required to access this resource',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 402:
        return PaymentRequiredFailure(
          message: message ?? 'Payment is required to access this resource',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 403:
        return ForbiddenFailure(
          message: message ?? 'Access to this resource is forbidden',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 405:
        return MethodNotAllowedFailure(
          message: message ?? 'This request method is not allowed',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 406:
        return NotAcceptableFailure(
          message:
              message ?? 'The server cannot provide an acceptable response',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 407:
        return ProxyAuthenticationRequiredFailure(
          message: message ?? 'Proxy authentication is required',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 408:
        return RequestTimeoutFailure(
          message: message ?? 'The server did not receive the request in time',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 409:
        return ConflictFailure(
          message:
              message ??
              'The request conflicts with the current resource state',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 410:
        return GoneFailure(
          message: message ?? 'The resource is no longer available',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 411:
        return LengthRequiredFailure(
          message: message ?? 'The request must include a content length',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 412:
        return PreconditionFailedFailure(
          message: message ?? 'A request precondition failed',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 413:
        return PayloadTooLargeFailure(
          message: message ?? 'The request payload is too large',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 414:
        return UriTooLongFailure(
          message: message ?? 'The request address is too long',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 415:
        return UnsupportedMediaTypeFailure(
          message: message ?? 'The request media type is not supported',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 416:
        return RangeNotSatisfiableFailure(
          message: message ?? 'The requested range cannot be served',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 417:
        return ExpectationFailedFailure(
          message: message ?? 'The request expectation could not be met',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 421:
        return MisdirectedRequestFailure(
          message: message ?? 'The request was sent to the wrong server',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 422:
        return UnprocessableEntityFailure(
          message: message ?? 'The request could not be processed',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 423:
        return LockedFailure(
          message: message ?? 'The resource is locked',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 424:
        return FailedDependencyFailure(
          message: message ?? 'A dependent request failed',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 425:
        return TooEarlyFailure(
          message:
              message ?? 'The request was rejected because it may be replayed',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 426:
        return UpgradeRequiredFailure(
          message: message ?? 'The request requires a protocol upgrade',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 428:
        return PreconditionRequiredFailure(
          message: message ?? 'The request must include a precondition',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 429:
        return TooManyRequestsFailure(
          message: message ?? 'Too many requests. Try again later',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 431:
        return RequestHeaderFieldsTooLargeFailure(
          message: message ?? 'The request headers are too large',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 451:
        return UnavailableForLegalReasonsFailure(
          message: message ?? 'The resource is unavailable for legal reasons',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 499:
        return ClientClosedRequestFailure(
          message: message ?? 'The client closed the request',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      default:
        return null;
    }
  }
}
