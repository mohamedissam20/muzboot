import 'dart:io';
import 'package:dio/dio.dart';

import 'package:shopping/user/core/error/app_error.dart';
import '../format_failures/format_failures.dart';
import 'network_failures.dart';

class NetworkFailureMapper {
  const NetworkFailureMapper._();

  /// Maps DioException to appropriate network failure
  static AppError fromDioException(DioException e, StackTrace? st) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          return _fromSocketException(e.error as SocketException, st);
        }
        return NoInternetConnectionFailure(raw: e, stackTrace: st);

      case DioExceptionType.cancel:
        return CancelledRequestFailure(raw: e, stackTrace: st);

      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return ConnectionTimeoutFailure(raw: e, stackTrace: st);

      case DioExceptionType.badCertificate:
        return BadCertificateFailure(raw: e, stackTrace: st);

      case DioExceptionType.badResponse:
        return _fromBadResponse(e, st);

      default:
        return DioFailure(
          message: e.message ?? 'Unexpected network error',
          raw: e,
          stackTrace: st,
        );
    }
  }

  /// Maps HTTP status codes and response data to network failures
  static AppError _fromBadResponse(DioException e, StackTrace? st) {
    final response = e.response;
    final status = response?.statusCode;
    final data = response?.data;

    // Check for gateway/proxy blocking (HTML response for API)
    if (data is String && data.contains('<html')) {
      return ServiceBlockedFailure(raw: e, stackTrace: st);
    }

    // Handle HTTP status codes
    switch (status) {
      case 400:
        return BadRequestFailure(raw: e, stackTrace: st);
      case 401:
        if (_containsAny(data?.toString().toLowerCase(), const <String>[
          'token',
          'expired',
          'session',
        ])) {
          return SessionExpiredFailure(raw: e, stackTrace: st);
        }
        return UnauthorizedFailure(raw: e, stackTrace: st);
      case 403:
        if (_containsAny(data?.toString().toLowerCase(), const <String>[
          'role',
          'permission',
          'not allowed',
        ])) {
          return InsufficientRoleFailure(raw: e, stackTrace: st);
        }
        return ForbiddenFailure(raw: e, stackTrace: st);
      case 404:
        return NotFoundFailure(raw: e, stackTrace: st);
      case 408:
        return ConnectionTimeoutFailure(
          message: 'Request timeout',
          raw: e,
          stackTrace: st,
        );
      case 409:
        return ConflictFailure(raw: e, stackTrace: st);
      case 413:
        return PayloadTooLargeFailure(raw: e, stackTrace: st);
      case 415:
        return UnsupportedMediaTypeFailure(raw: e, stackTrace: st);
      case 422:
        return UnprocessableEntityFailure(raw: e, stackTrace: st);
      case 423:
        return AccountLockedFailure(raw: e, stackTrace: st);
      case 429:
        return TooManyRequestsFailure(raw: e, stackTrace: st);
      case 499:
        return CancelledRequestFailure(raw: e, stackTrace: st);
      case 500:
        return ServerFailure(
          message: 'Internal server error',
          code: 500,
          raw: e,
          stackTrace: st,
        );
      case 502:
        return ServerFailure(
          message: 'Bad gateway',
          type: 'BAD_GATEWAY',
          code: 502,
          raw: e,
          stackTrace: st,
        );
      case 503:
        return ServiceUnavailableFailure(raw: e, stackTrace: st);
      case 504:
        return ServerFailure(
          message: 'Gateway timeout',
          type: 'GATEWAY_TIMEOUT',
          code: 504,
          raw: e,
          stackTrace: st,
        );
      case 507:
        return DiskFullFailure(raw: e, stackTrace: st);

      default:
        if (status != null && status >= 500) {
          return ServerFailure(
            message: 'Server error',
            code: status,
            raw: e,
            stackTrace: st,
          );
        }
        if (status != null) {
          return DioFailure(
            message: 'HTTP error $status',
            code: status,
            raw: e,
            stackTrace: st,
          );
        }
        return InvalidResponseFailure(raw: e, stackTrace: st);
    }
  }

  /// Maps SocketException to appropriate connectivity failure
  static AppError _fromSocketException(SocketException e, [StackTrace? st]) {
    final message = e.message.toLowerCase();
    final osErrorCode = e.osError?.errorCode;

    if (message.contains('failed host lookup') ||
        message.contains('getaddrinfo')) {
      return DnsResolutionFailure(message: e.message, raw: e, stackTrace: st);
    }

    if (osErrorCode == 111 ||
        osErrorCode == 61 ||
        message.contains('connection refused')) {
      return ConnectionRefusedFailure(
        message: e.message,
        raw: e,
        stackTrace: st,
      );
    }

    if (osErrorCode == 101 ||
        osErrorCode == 51 ||
        osErrorCode == 113 ||
        osErrorCode == 65 ||
        message.contains('network is unreachable') ||
        message.contains('no route to host')) {
      return NetworkUnavailableFailure(
        message: e.message,
        raw: e,
        stackTrace: st,
      );
    }

    return NoInternetConnectionFailure(
      message: e.message,
      raw: e,
      stackTrace: st,
    );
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
