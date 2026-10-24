import 'dart:io';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failure_mapper.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';

import '../failure.dart';
import '../format_failures/format_failures.dart';
import 'network_failures.dart';

class NetworkFailureMapper {
  const NetworkFailureMapper._();

  /// Maps DioException to appropriate network failure
  static Failure fromDioException(DioException e, [StackTrace? st]) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          return _fromSocketException(e.error as SocketException, st);
        }
        return NoInternetConnectionFailure(rawError: e, stackTrace: st);

      case DioExceptionType.cancel:
        return CancelledRequestFailure(rawError: e, stackTrace: st);

      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return ConnectionTimeoutFailure(rawError: e, stackTrace: st);

      case DioExceptionType.badCertificate:
        return BadCertificateFailure(rawError: e, stackTrace: st);

      case DioExceptionType.badResponse:
        return _fromBadResponse(e, st);

      default:
        return DioFailure(message: e.message ?? 'Unexpected network error', rawError: e, stackTrace: st);
    }
  }

  /// Maps HTTP status codes and response data to network failures
  static Failure _fromBadResponse(DioException e, [StackTrace? st]) {
    final dynamic data = e.response?.data;

    // HTML response
    if (data is String && data.contains('<html')) {
      return ServiceBlockedFailure(rawError: e, stackTrace: st);
    }

    if (data is! Map<String, dynamic>) {
      return DioFailure(message: e.message ?? 'Unknown error', rawError: e, stackTrace: st);
    }

    final String errorCode = _extractErrorCode(data);

    switch (errorCode) {
      case '400':
        return BadResponseFailureMapper.fromBadResponseFailure(e,st);
      case '401':
        if (_containsAny(data.toString().toLowerCase(), const <String>['token', 'expired', 'session'])) {
          return SessionExpiredFailure(rawError: e, stackTrace: st);
        }
        return UnauthorizedFailure(rawError: e, stackTrace: st);
      case '403':
        if (_containsAny(data.toString().toLowerCase(), const <String>['role', 'permission', 'not allowed'])) {
          return InsufficientRoleFailure(rawError: e, stackTrace: st);
        }
        return ForbiddenFailure(rawError: e, stackTrace: st);
      case '404':
        return NotFoundFailure(rawError: e, stackTrace: st);
      case '408':
        return ConnectionTimeoutFailure(message: 'Request timeout', rawError: e, stackTrace: st);
      case '409':
        return ConflictFailure(rawError: e, stackTrace: st);
      case '413':
        return PayloadTooLargeFailure(rawError: e, stackTrace: st);
      case '415':
        return UnsupportedMediaTypeFailure(rawError: e, stackTrace: st);
      case '422':
        return UnprocessableEntityFailure(rawError: e, stackTrace: st);
      case '423':
        return AccountLockedFailure(rawError: e, stackTrace: st);
      case '429':
        return TooManyRequestsFailure(rawError: e, stackTrace: st);
      case '499':
        return CancelledRequestFailure(rawError: e, stackTrace: st);
      case '500':
        return ServerFailure(message: 'Internal server error', code: '500', rawError: e, stackTrace: st);
      case '502':
        return ServerFailure(message: 'Bad gateway', code: '502', rawError: e, stackTrace: st);
      case '503':
        return ServiceUnavailableFailure(rawError: e, stackTrace: st);
      case '504':
        return ServerFailure(message: 'Gateway timeout', code: '504', rawError: e, stackTrace: st);
      case '507':
        return DiskFullFailure(rawError: e, stackTrace: st);

      default:
        return DioFailure(message: e.message ?? 'Unexpected error', code: errorCode, rawError: e, stackTrace: st);
    }
  }

  static String _extractErrorCode(dynamic data) {
    final String dummyCode = '400';

    // Firebase error format
    // {
    //   "error": {
    //   "code": 404,
    //   "message": r'^Document ".*" not found\.$',
    //   "status": "NOT_FOUND"
    //   }
    // }
    if (data is Map<String, dynamic>) {
      if (data.containsKey('error') && data['error'] is Map<String, dynamic>) {
        return data['error']['code']?.toString() ?? dummyCode;
      }
    }
    // Supabase error format
    // {
    //   "statusCode": "404",
    //   "error": "not_found",
    //   "message": "Object not found"
    // }
    if (data.containsKey('statusCode') && data.containsKey('error') && data.containsKey('message') && data['error'] is String) {
      return data['statusCode']?.toString() ?? dummyCode;
    }

    // Backend error format
    // {
    //   "errorCode": 404,
    //   "status": "Not_Found"
    //   "message": "Object not found"
    // }
    if (data.containsKey('errorCode') && data.containsKey('message')) {
      return data['errorCode']?.toString() ?? dummyCode;
    }

    return dummyCode;
  }

  /// Maps SocketException to appropriate connectivity failure
  static Failure _fromSocketException(SocketException e, [StackTrace? st]) {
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

  /// Helper to check if any needle is contained in source
  static bool _containsAny(String? source, List<String> needles) {
    if (source == null) return false;
    for (final needle in needles) {
      if (source.contains(needle)) return true;
    }
    return false;
  }
}
