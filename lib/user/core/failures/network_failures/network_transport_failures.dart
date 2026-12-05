import '../failure.dart';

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
    super.message = 'Proxy connection failed',
    required super.rawError,
    required super.stackTrace,
  });
}

class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure({
    super.message = 'Secure connection could not be established',
    required super.rawError,
    required super.stackTrace,
  });
}

class BadCertificateFailure extends SslHandshakeFailure {
  const BadCertificateFailure({
    super.message = 'The server certificate is invalid',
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

class RedirectFailure extends NetworkFailure {
  const RedirectFailure({
    super.message = 'Too many redirects',
    required super.rawError,
    required super.stackTrace,
  });
}

class InvalidResponseFailure extends NetworkFailure {
  const InvalidResponseFailure({
    super.message = 'The server returned an invalid response',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkRequestFailure extends NetworkFailure {
  const NetworkRequestFailure({
    super.message = 'The network request failed',
    super.code,
    required super.rawError,
    required super.stackTrace,
  });
}
