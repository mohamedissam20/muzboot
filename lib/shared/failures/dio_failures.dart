import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Network / HTTP Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all network-related failures.
class NetworkFailure extends Failure {
  const NetworkFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// Device has no internet connectivity at all.
class NoInternetFailure extends NetworkFailure {
  const NoInternetFailure([super.message = 'No internet connection'])
    : super(code: 'NO_INTERNET');
}

/// The request took too long to be sent or a response was not received in time.
class ConnectionTimeoutFailure extends NetworkFailure {
  const ConnectionTimeoutFailure([super.message = 'Connection timed out'])
    : super(code: 'CONNECTION_TIMEOUT');
}

/// The SSL/TLS certificate of the server is invalid or untrusted.
class BadCertificateFailure extends NetworkFailure {
  const BadCertificateFailure([super.message = 'Invalid SSL certificate'])
    : super(code: 'BAD_CERTIFICATE');
}

/// The request was explicitly cancelled (e.g. via a CancelToken).
class CancelledRequestFailure extends NetworkFailure {
  const CancelledRequestFailure([super.message = 'Request was cancelled'])
    : super(code: 'REQUEST_CANCELLED');
}

/// The server returned HTTP 400 — malformed request.
class BadRequestFailure extends NetworkFailure {
  final int? statusCode;
  const BadRequestFailure([super.message = 'Bad request'])
    : statusCode = 400,
      super(code: 'BAD_REQUEST');
}

/// The server returned HTTP 401 — authentication required.
class UnauthorizedFailure extends NetworkFailure {
  const UnauthorizedFailure([super.message = 'Unauthorized — please log in'])
    : super(code: 'UNAUTHORIZED');
}

/// The server returned HTTP 403 — access is forbidden.
class ForbiddenFailure extends NetworkFailure {
  const ForbiddenFailure([super.message = 'Access forbidden'])
    : super(code: 'FORBIDDEN');
}

/// The requested resource was not found (HTTP 404).
class NotFoundFailure extends NetworkFailure {
  const NotFoundFailure([super.message = 'Resource not found'])
    : super(code: 'NOT_FOUND');
}

/// A document/record with the same identifier already exists (HTTP 409).
class ConflictFailure extends NetworkFailure {
  const ConflictFailure([super.message = 'Resource already exists'])
    : super(code: 'CONFLICT');
}

/// Request entity is too large (HTTP 413).
class PayloadTooLargeFailure extends NetworkFailure {
  const PayloadTooLargeFailure([super.message = 'Payload too large'])
    : super(code: 'PAYLOAD_TOO_LARGE');
}

/// The server is refusing to process because of unsupported media type (HTTP 415).
class UnsupportedMediaTypeFailure extends NetworkFailure {
  const UnsupportedMediaTypeFailure([super.message = 'Unsupported media type'])
    : super(code: 'UNSUPPORTED_MEDIA_TYPE');
}

/// Client was rate-limited by the server (HTTP 429).
class TooManyRequestsFailure extends NetworkFailure {
  const TooManyRequestsFailure([
    super.message = 'Too many requests — please try again later',
  ]) : super(code: 'TOO_MANY_REQUESTS');
}

/// A general server-side failure (HTTP 5xx).
class ServerFailure extends NetworkFailure {
  final int? statusCode;
  const ServerFailure(
    super.message, {
    this.statusCode,
    super.originalException,
    super.stackTrace,
  }) : super(code: 'SERVER_ERROR');
}

/// The server is temporarily unavailable (HTTP 503).
class ServiceUnavailableFailure extends ServerFailure {
  const ServiceUnavailableFailure([
    super.message = 'Service temporarily unavailable',
  ]) : super(statusCode: 503);
}

/// Too many redirects were followed.
class RedirectFailure extends NetworkFailure {
  const RedirectFailure([super.message = 'Too many redirects'])
    : super(code: 'REDIRECT_LOOP');
}

/// The response body could not be parsed or had an unexpected format.
class InvalidResponseFailure extends NetworkFailure {
  const InvalidResponseFailure([super.message = 'Invalid server response'])
    : super(code: 'INVALID_RESPONSE');
}

/// The request was blocked by the server or a proxy (e.g. HTML returned for API call).
class ServiceBlockedFailure extends NetworkFailure {
  const ServiceBlockedFailure([super.message = 'Service blocked by provider'])
    : super(code: 'SERVICE_BLOCKED');
}

// ─────────────────────────────────────────────────────────────────────────────
// Backward-compatible aliases
// ─────────────────────────────────────────────────────────────────────────────

/// General Dio / HTTP failure with an optional [statusCode].
/// Use the more specific subclasses above when possible.
class DioFailure extends NetworkFailure {
  final int? statusCode;
  const DioFailure(
    super.message, {
    this.statusCode,
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// @deprecated — use [CancelledRequestFailure] instead.
class CancelTokenFailure extends CancelledRequestFailure {
  const CancelTokenFailure([super.message]);
}

/// @deprecated — use [NotFoundFailure] instead.
class DocumentNotFoundFailure extends NotFoundFailure {
  const DocumentNotFoundFailure([super.message]);
}

/// @deprecated — use [ConflictFailure] instead.
class DocumentAlreadyExistsFailure extends ConflictFailure {
  const DocumentAlreadyExistsFailure([super.message]);
}
