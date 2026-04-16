import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Connectivity Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all connectivity-related failures.
class ConnectivityFailure extends NetworkFailure {
  const ConnectivityFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The device has no active internet connection.
class NoInternetConnectionFailure extends ConnectivityFailure {
  const NoInternetConnectionFailure([
    super.message = 'No internet connection',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'NO_INTERNET',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// The app is configured to use Wi-Fi only but is on mobile data.
class WifiOnlyRestrictionFailure extends ConnectivityFailure {
  const WifiOnlyRestrictionFailure([
    super.message = 'This operation requires a Wi-Fi connection',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'WIFI_ONLY',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// A VPN connection is required before this operation can proceed.
class VpnRequiredFailure extends ConnectivityFailure {
  const VpnRequiredFailure([
    super.message = 'A VPN connection is required',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'VPN_REQUIRED',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// The proxy server rejected or blocked the request.
class ProxyFailure extends ConnectivityFailure {
  const ProxyFailure([
    super.message = 'Proxy server error',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'PROXY_ERROR',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// The SSL/TLS handshake could not be completed.
class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure([
    super.message = 'SSL handshake failed',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'SSL_HANDSHAKE',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// DNS resolution failed — the hostname could not be resolved.
class DnsResolutionFailure extends ConnectivityFailure {
  const DnsResolutionFailure([
    super.message = 'DNS resolution failed',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'DNS_RESOLUTION',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// The remote host actively refused the connection.
class ConnectionRefusedFailure extends ConnectivityFailure {
  const ConnectionRefusedFailure([
    super.message = 'Connection refused by server',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'CONNECTION_REFUSED',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}

/// The network interface is in an unknown/unexpected state.
class NetworkUnavailableFailure extends ConnectivityFailure {
  const NetworkUnavailableFailure([
    super.message = 'Network is unavailable',
    String? code,
    Object? originalException,
    StackTrace? stackTrace,
  ]) : super(
         code: code ?? 'NETWORK_UNAVAILABLE',
         originalException: originalException,
         stackTrace: stackTrace,
       );
}
