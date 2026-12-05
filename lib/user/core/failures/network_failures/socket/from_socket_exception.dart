import 'dart:io';

import '../../failure.dart';
import 'socket_failures.dart';

class FromSocketException {
  static Failure fromSocketException(
    SocketException error, [
    StackTrace? stackTrace,
  ]) {
    final String details = '${error.message} ${error.osError?.message ?? ''}'
        .toLowerCase();

    if (details.contains('failed host lookup') ||
        details.contains('getaddrinfo') ||
        details.contains('name or service not known') ||
        details.contains('no address associated with hostname')) {
      return DnsResolutionFailure(rawError: error, stackTrace: stackTrace);
    }

    if (details.contains('connection refused')) {
      return ConnectionRefusedFailure(rawError: error, stackTrace: stackTrace);
    }

    if (details.contains('network is unreachable') ||
        details.contains('no route to host') ||
        details.contains('network is down')) {
      return NetworkUnavailableFailure(rawError: error, stackTrace: stackTrace);
    }

    if (details.contains('no internet') ||
        details.contains('network is unavailable')) {
      return NoInternetConnectionFailure(
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    return SocketFailure(
      message: error.message.isEmpty
          ? 'The network connection could not be completed'
          : error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
