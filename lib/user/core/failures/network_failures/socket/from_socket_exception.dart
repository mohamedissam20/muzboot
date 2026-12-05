import 'dart:io';

import 'package:shopping/user/core/failures/network_failures/socket/socket_failures.dart';

import '../../failure.dart';

class FromSocketException {
  /// Maps SocketException to appropriate connectivity failure
  static Failure fromSocketException(SocketException e, [StackTrace? st]) {
    final message = e.message.toLowerCase();
    final osErrorCode = e.osError?.errorCode;

    if (message.contains('failed host lookup') || message.contains('getaddrinfo')) {
      return DnsResolutionFailure(rawError: e, stackTrace: st);
    }

    if (osErrorCode == 111 || osErrorCode == 61 || message.contains('connection refused')) {
      return ConnectionRefusedFailure(rawError: e, stackTrace: st);
    }

    if (osErrorCode == 101 || osErrorCode == 51 || osErrorCode == 113 || osErrorCode == 65 || message.contains('network is unreachable') || message.contains('no route to host')) {
      return NetworkUnavailableFailure(rawError: e, stackTrace: st);
    }

    return NoInternetConnectionFailure(rawError: e, stackTrace: st);
  }
}
