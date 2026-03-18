import 'failure_abstract_class.dart';

// ─────────────────────────────────────────────────────────────────────────────
// Connectivity Failures
// ─────────────────────────────────────────────────────────────────────────────

/// Base for all connectivity-related failures.
class ConnectivityFailure extends Failure {
  const ConnectivityFailure(
    super.message, {
    super.code,
    super.originalException,
    super.stackTrace,
  });
}

/// The device has no active internet connection.
class NoInternetConnectionFailure extends ConnectivityFailure {
  const NoInternetConnectionFailure([super.message = 'No internet connection'])
    : super(code: 'NO_INTERNET');
}

/// The app is configured to use Wi-Fi only but is on mobile data.
class WifiOnlyRestrictionFailure extends ConnectivityFailure {
  const WifiOnlyRestrictionFailure([
    super.message = 'This operation requires a Wi-Fi connection',
  ]) : super(code: 'WIFI_ONLY');
}

/// A VPN connection is required before this operation can proceed.
class VpnRequiredFailure extends ConnectivityFailure {
  const VpnRequiredFailure([super.message = 'A VPN connection is required'])
    : super(code: 'VPN_REQUIRED');
}

/// The proxy server rejected or blocked the request.
class ProxyFailure extends ConnectivityFailure {
  const ProxyFailure([super.message = 'Proxy server error'])
    : super(code: 'PROXY_ERROR');
}

/// The SSL/TLS handshake could not be completed.
class SslHandshakeFailure extends ConnectivityFailure {
  const SslHandshakeFailure([super.message = 'SSL handshake failed'])
    : super(code: 'SSL_HANDSHAKE');
}

/// DNS resolution failed — the hostname could not be resolved.
class DnsResolutionFailure extends ConnectivityFailure {
  const DnsResolutionFailure([super.message = 'DNS resolution failed'])
    : super(code: 'DNS_RESOLUTION');
}

/// The remote host actively refused the connection.
class ConnectionRefusedFailure extends ConnectivityFailure {
  const ConnectionRefusedFailure([
    super.message = 'Connection refused by server',
  ]) : super(code: 'CONNECTION_REFUSED');
}

/// The network interface is in an unknown/unexpected state.
class NetworkUnavailableFailure extends ConnectivityFailure {
  const NetworkUnavailableFailure([super.message = 'Network is unavailable'])
    : super(code: 'NETWORK_UNAVAILABLE');
}
