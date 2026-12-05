import 'package:shopping/user/core/failures/network_failures/network_failures.dart';

abstract class SocketFailures extends ConnectivityFailure {
  const SocketFailures({required super.message, required super.rawError, required super.stackTrace});
}

class DnsResolutionFailure extends SocketFailures {
  const DnsResolutionFailure({super.message = 'DNS resolution failed', required super.rawError, required super.stackTrace});
}

class ConnectionRefusedFailure extends SocketFailures {
  const ConnectionRefusedFailure({super.message = 'Connection refused by server', required super.rawError, required super.stackTrace});
}

class NetworkUnavailableFailure extends SocketFailures {
  const NetworkUnavailableFailure({super.message = 'Network is unavailable', required super.rawError, required super.stackTrace});
}

class NoInternetConnectionFailure extends SocketFailures {
  const NoInternetConnectionFailure({super.message = 'No internet connection', required super.rawError, required super.stackTrace});
}
