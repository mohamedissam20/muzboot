import '../../failure.dart';
import 'server_error_failures.dart';

class FromServerHttpStatus {
  static Failure? fromStatusCode({
    required int statusCode,
    required Object rawError,
    StackTrace? stackTrace,
    String? message,
    required String responseCode,
  }) {
    switch (statusCode) {
      case 500:
      case 502:
      case 504:
        return ServerFailure(
          message: message ?? 'The server could not complete the request',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 501:
        return HttpNotImplementedFailure(
          message: message ?? 'The server does not support this operation',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 503:
        return ServiceUnavailableFailure(
          message: message ?? 'The service is temporarily unavailable',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 505:
        return HttpVersionNotSupportedFailure(
          message: message ?? 'The HTTP version is not supported',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 506:
        return VariantAlsoNegotiatesFailure(
          message:
              message ?? 'The server could not negotiate a response variant',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 507:
        return InsufficientStorageFailure(
          message:
              message ??
              'The server does not have enough storage to complete the request',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 508:
        return LoopDetectedFailure(
          message: message ?? 'The server detected an infinite request loop',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 509:
        return BandwidthLimitExceededFailure(
          message: message ?? 'The server bandwidth limit was exceeded',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 510:
        return NotExtendedFailure(
          message: message ?? 'The request requires an unsupported extension',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 511:
        return NetworkAuthenticationRequiredFailure(
          message: message ?? 'Network authentication is required',
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      default:
        return null;
    }
  }
}
