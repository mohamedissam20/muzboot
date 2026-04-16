import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/failures/failures.dart';

void main() {
  print('--- Testing FailureMapper Connectivity Updates ---\n');

  // Test 1: DNS Failure (Failed host lookup)
  final dnsException = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.connectionError,
    error: const SocketException('Failed host lookup: google.com'),
  );
  final dnsFailure = FailureMapper.fromException(dnsException);
  _assert(dnsFailure is DnsResolutionFailure, 'DNS Failure Mapping');

  // Test 2: Connection Refused (Code 111)
  final refusedException = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.connectionError,
    error: const SocketException(
      'Connection refused',
      osError: OSError('Connection refused', 111),
    ),
  );
  final refusedFailure = FailureMapper.fromException(refusedException);
  _assert(refusedFailure is ConnectionRefusedFailure, 'Connection Refused Mapping');

  // Test 3: Network Unavailable (Code 101)
  final unreachableException = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.connectionError,
    error: const SocketException(
      'Network is unreachable',
      osError: OSError('Network unreachable', 101),
    ),
  );
  final unreachableFailure = FailureMapper.fromException(unreachableException);
  _assert(unreachableFailure is NetworkUnavailableFailure, 'Network Unreachable Mapping');

  // Test 4: General Connection Error (Fallback)
  final generalException = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.connectionError,
    error: const SocketException('Random socket error'),
  );
  final generalFailure = FailureMapper.fromException(generalException);
  _assert(generalFailure is NoInternetConnectionFailure, 'General Connection Fallback Mapping');

  // Test 5: Bad Certificate
  final certException = DioException(
    requestOptions: RequestOptions(path: ''),
    type: DioExceptionType.badCertificate,
  );
  final certFailure = FailureMapper.fromException(certException);
  _assert(certFailure is SslHandshakeFailure, 'Bad Certificate Mapping');
  
  print('\nAll tests passed successfully!');
}

void _assert(bool condition, String label) {
  if (condition) {
    print('[PASS] $label');
  } else {
    print('[FAIL] $label');
    exit(1);
  }
}
