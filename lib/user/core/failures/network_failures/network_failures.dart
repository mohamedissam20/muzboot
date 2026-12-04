import '../failure.dart';

// DiskFullFailure (FileSystemFailure subclass) is used for HTTP 507 mapping.

// ──── Network Failures ────────────────────────────────────────────────────────────

class NetworkFailure extends Failure {
  const NetworkFailure({
    super.message = 'Network error',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectivityFailure extends NetworkFailure {
  const ConnectivityFailure({
    super.message = 'Connectivity error',
    required super.rawError,
    required super.stackTrace,
  });
}

class NoInternetConnectionFailure extends ConnectivityFailure {
  const NoInternetConnectionFailure({
    super.message = 'No internet connection',
    required super.rawError,
    required super.stackTrace,
  });
}

class WifiOnlyRestrictionFailure extends ConnectivityFailure {
  const WifiOnlyRestrictionFailure({
    super.message = 'This operation requires a Wi-Fi connection',
    required super.rawError,
    required super.stackTrace,
  });
}

class VpnRequiredFailure extends ConnectivityFailure {
  const VpnRequiredFailure({
    super.message = 'A VPN connection is required',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProxyFailure extends ConnectivityFailure {
  const ProxyFailure({
    super.message = 'Proxy server error',
    required super.rawError,
    required super.stackTrace,
  });
}

class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure({
    super.message = 'SSL handshake failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DnsResolutionFailure extends ConnectivityFailure {
  const DnsResolutionFailure({
    super.message = 'DNS resolution failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectionRefusedFailure extends ConnectivityFailure {
  const ConnectionRefusedFailure({
    super.message = 'Connection refused by server',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkUnavailableFailure extends ConnectivityFailure {
  const NetworkUnavailableFailure({
    super.message = 'Network is unavailable',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectionTimeoutFailure extends NetworkFailure {
  const ConnectionTimeoutFailure({
    super.message = 'Connection timed out',
    super.code = "408",
    required super.rawError,
    required super.stackTrace,
  });
}

class BadCertificateFailure extends SslHandshakeFailure {
  const BadCertificateFailure({
    super.message = 'Invalid SSL certificate',
    required super.rawError,
    required super.stackTrace,
  });
}

class CancelledRequestFailure extends NetworkFailure {
  const CancelledRequestFailure({
    super.message = 'Request was cancelled',
    required super.rawError,
    required super.stackTrace,
  });
}

class BadRequestFailure extends NetworkFailure {
  const BadRequestFailure({
    super.message = 'Bad request',
    super.code = '400',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnauthorizedFailure extends NetworkFailure {
  const UnauthorizedFailure({
    super.message = 'Unauthorized - please log in',
    super.code = '401',
    required super.rawError,
    required super.stackTrace,
  });
}

class PaymentRequiredFailure extends NetworkFailure {
  const PaymentRequiredFailure({
    super.message = 'Payment is required to access this resource',
    super.code = '402',
    required super.rawError,
    required super.stackTrace,
  });
}

class ForbiddenFailure extends NetworkFailure {
  const ForbiddenFailure({
    super.message = 'Access forbidden',
    super.code = '403',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotFoundFailure extends NetworkFailure {
  const NotFoundFailure({
    super.message = 'Resource not found',
    super.code = '404',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConflictFailure extends NetworkFailure {
  const ConflictFailure({
    super.message = 'Resource already exists',
    super.code = '409',
    required super.rawError,
    required super.stackTrace,
  });
}

class PayloadTooLargeFailure extends NetworkFailure {
  const PayloadTooLargeFailure({
    super.message = 'Payload too large',
    super.code = '413',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnsupportedMediaTypeFailure extends NetworkFailure {
  const UnsupportedMediaTypeFailure({
    super.message = 'Unsupported media type',
    super.code = '415',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServerFailure extends NetworkFailure {
  const ServerFailure({
    super.message = 'Server error',
    super.code = '500',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServiceUnavailableFailure extends ServerFailure {
  const ServiceUnavailableFailure({
    super.message = 'Service temporarily unavailable',
    super.code = '503',
    required super.rawError,
    required super.stackTrace,
  });
}

class RedirectFailure extends NetworkFailure {
  const RedirectFailure({
    super.message = 'Too many redirects',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidResponseFailure extends NetworkFailure {
  const InvalidResponseFailure({
    super.message = 'Invalid server response',
    required super.rawError,
    required super.stackTrace,
  });
}

class ServiceBlockedFailure extends NetworkFailure {
  const ServiceBlockedFailure({
    super.message = 'Service blocked by provider',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnprocessableEntityFailure extends NetworkFailure {
  const UnprocessableEntityFailure({
    super.message = 'We could not process that request. Please check your information and try again.',
    super.code = '422',
    required super.rawError,
    required super.stackTrace,
  });
}

class FailedDependencyFailure extends NetworkFailure {
  const FailedDependencyFailure({
    super.message = 'The request failed because a dependent request failed',
    super.code = '424',
    required super.rawError,
    required super.stackTrace,
  });
}

class TooManyRequestsFailure extends NetworkFailure {
  const TooManyRequestsFailure({
    super.message = 'Too many attempts - try again later',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}

class MethodNotAllowedFailure extends NetworkFailure {
  const MethodNotAllowedFailure({
    super.message = 'Method not allowed',
    super.code = '405',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotAcceptableFailure extends NetworkFailure {
  const NotAcceptableFailure({
    super.message = 'The server cannot provide an acceptable response',
    super.code = '406',
    required super.rawError,
    required super.stackTrace,
  });
}

class ProxyAuthenticationRequiredFailure extends NetworkFailure {
  const ProxyAuthenticationRequiredFailure({
    super.message = 'Proxy authentication is required',
    super.code = '407',
    required super.rawError,
    required super.stackTrace,
  });
}

class GoneFailure extends NetworkFailure {
  const GoneFailure({
    super.message = 'The requested resource is no longer available',
    super.code = '410',
    required super.rawError,
    required super.stackTrace,
  });
}

class LengthRequiredFailure extends NetworkFailure {
  const LengthRequiredFailure({
    super.message = 'The request must include a content length',
    super.code = '411',
    required super.rawError,
    required super.stackTrace,
  });
}

class PreconditionFailedFailure extends NetworkFailure {
  const PreconditionFailedFailure({
    super.message = 'The request precondition failed',
    super.code = '412',
    required super.rawError,
    required super.stackTrace,
  });
}

class UriTooLongFailure extends NetworkFailure {
  const UriTooLongFailure({
    super.message = 'The request URI is too long',
    super.code = '414',
    required super.rawError,
    required super.stackTrace,
  });
}

class RangeNotSatisfiableFailure extends NetworkFailure {
  const RangeNotSatisfiableFailure({
    super.message = 'The requested range cannot be served',
    super.code = '416',
    required super.rawError,
    required super.stackTrace,
  });
}

class ExpectationFailedFailure extends NetworkFailure {
  const ExpectationFailedFailure({
    super.message = 'The request expectation could not be met',
    super.code = '417',
    required super.rawError,
    required super.stackTrace,
  });
}

class MisdirectedRequestFailure extends NetworkFailure {
  const MisdirectedRequestFailure({
    super.message = 'The request was sent to the wrong server',
    super.code = '421',
    required super.rawError,
    required super.stackTrace,
  });
}

class TooEarlyFailure extends NetworkFailure {
  const TooEarlyFailure({
    super.message = 'The request was rejected because it may be replayed',
    super.code = '425',
    required super.rawError,
    required super.stackTrace,
  });
}

class UpgradeRequiredFailure extends NetworkFailure {
  const UpgradeRequiredFailure({
    super.message = 'The request requires a protocol upgrade',
    super.code = '426',
    required super.rawError,
    required super.stackTrace,
  });
}

class PreconditionRequiredFailure extends NetworkFailure {
  const PreconditionRequiredFailure({
    super.message = 'The request must include a precondition',
    super.code = '428',
    required super.rawError,
    required super.stackTrace,
  });
}

class RequestHeaderFieldsTooLargeFailure extends NetworkFailure {
  const RequestHeaderFieldsTooLargeFailure({
    super.message = 'The request headers are too large',
    super.code = '431',
    required super.rawError,
    required super.stackTrace,
  });
}

class UnavailableForLegalReasonsFailure extends NetworkFailure {
  const UnavailableForLegalReasonsFailure({
    super.message = 'The resource is unavailable for legal reasons',
    super.code = '451',
    required super.rawError,
    required super.stackTrace,
  });
}

class HttpNotImplementedFailure extends NetworkFailure {
  const HttpNotImplementedFailure({
    super.message = 'The server does not support this operation',
    super.code = '501',
    required super.rawError,
    required super.stackTrace,
  });
}

class HttpVersionNotSupportedFailure extends NetworkFailure {
  const HttpVersionNotSupportedFailure({
    super.message = 'The HTTP version is not supported',
    super.code = '505',
    required super.rawError,
    required super.stackTrace,
  });
}

class VariantAlsoNegotiatesFailure extends NetworkFailure {
  const VariantAlsoNegotiatesFailure({
    super.message = 'The server configuration has a negotiation error',
    super.code = '506',
    required super.rawError,
    required super.stackTrace,
  });
}

class LoopDetectedFailure extends NetworkFailure {
  const LoopDetectedFailure({
    super.message = 'The server detected an infinite request loop',
    super.code = '508',
    required super.rawError,
    required super.stackTrace,
  });
}

class BandwidthLimitExceededFailure extends NetworkFailure {
  const BandwidthLimitExceededFailure({
    super.message = 'The server bandwidth limit was exceeded',
    super.code = '509',
    required super.rawError,
    required super.stackTrace,
  });
}

class NotExtendedFailure extends NetworkFailure {
  const NotExtendedFailure({
    super.message = 'The request requires an unsupported extension',
    super.code = '510',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkAuthenticationRequiredFailure extends NetworkFailure {
  const NetworkAuthenticationRequiredFailure({
    super.message = 'Network authentication is required',
    super.code = '511',
    required super.rawError,
    required super.stackTrace,
  });
}

class DioFailure extends NetworkFailure {
  const DioFailure({
    super.message = 'Network request failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
