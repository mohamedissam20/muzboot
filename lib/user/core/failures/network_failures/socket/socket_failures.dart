import '../network_transport_failures.dart';

class SocketFailure extends ConnectivityFailure {
  const SocketFailure({
    super.message = 'The network connection could not be completed',
    required super.rawError,
    required super.stackTrace,
  });
}

class DnsResolutionFailure extends SocketFailure {
  const DnsResolutionFailure({
    super.message = 'The server address could not be resolved',
    required super.rawError,
    required super.stackTrace,
  });
}

class ConnectionRefusedFailure extends SocketFailure {
  const ConnectionRefusedFailure({
    super.message = 'The remote server refused the connection',
    required super.rawError,
    required super.stackTrace,
  });
}

class NetworkUnavailableFailure extends SocketFailure {
  const NetworkUnavailableFailure({
    super.message = 'The network is unavailable',
    required super.rawError,
    required super.stackTrace,
  });
}

class NoInternetConnectionFailure extends SocketFailure {
  const NoInternetConnectionFailure({
    super.message = 'There is no internet connection',
    required super.rawError,
    required super.stackTrace,
  });
}
