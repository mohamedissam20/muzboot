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
          return fromSocketException(e.error as SocketException, st);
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
        return DioFailure(
          message: e.message ?? 'Unexpected network error',
          rawError: e,
          stackTrace: st,
        );
    }
  }

  /// Maps a socket failure whether it came directly from a stream or wrapped
  /// inside a DioException.
  static Failure fromSocketException(SocketException e, [StackTrace? st]) {
    return _fromSocketException(e, st);
  }

  /// Maps direct TLS failures emitted while opening a streaming connection.
  static Failure fromTlsException(TlsException e, [StackTrace? st]) {
    final message = e.message.isEmpty ? null : e.message;
    if (e is CertificateException) {
      return BadCertificateFailure(
        message: message ?? 'Invalid SSL certificate',
        rawError: e,
        stackTrace: st,
      );
    }
    return SslHandshakeFailure(
      message: message ?? 'SSL handshake failed',
      rawError: e,
      stackTrace: st,
    );
  }

  /// Maps HTTP protocol errors emitted directly by an I/O stream.
  static Failure fromHttpException(HttpException e, [StackTrace? st]) {
    return InvalidResponseFailure(
      message: e.message.isEmpty ? 'Invalid HTTP response' : e.message,
      rawError: e,
      stackTrace: st,
    );
  }

  /// Maps a redirect-limit error emitted directly by dart:io.
  static Failure fromRedirectException(RedirectException e, [StackTrace? st]) {
    return RedirectFailure(
      message: e.message.isEmpty ? 'Too many redirects' : e.message,
      rawError: e,
      stackTrace: st,
    );
  }

  /// Maps HTTP status codes and response data to network failures
  static Failure _fromBadResponse(DioException e, [StackTrace? st]) {
    final dynamic data = e.response?.data;

    // HTML response
    if (data is String && data.contains('<html')) {
      return ServiceBlockedFailure(rawError: e, stackTrace: st);
    }

    if (data is! Map<String, dynamic> && e.response?.statusCode == null) {
      return DioFailure(
        message: e.message ?? 'Unknown error',
        rawError: e,
        stackTrace: st,
      );
    }

    final bodyErrorCode = data is Map<String, dynamic>
        ? _extractErrorCode(data)
        : null;
    final responseCode = e.response?.statusCode?.toString();
    final errorCode = bodyErrorCode == null || bodyErrorCode == '400'
        ? responseCode ?? bodyErrorCode ?? '400'
        : bodyErrorCode;

    switch (errorCode) {
      case '400':
        return BadResponseFailureMapper.fromBadResponseFailure(e, st);
      case '401':
        if (_containsAny(data.toString().toLowerCase(), const <String>[
          'token',
          'expired',
          'session',
        ])) {
          return SessionExpiredFailure(rawError: e, stackTrace: st);
        }
        return UnauthorizedFailure(rawError: e, stackTrace: st);
      case '402':
        return PaymentRequiredFailure(rawError: e, stackTrace: st);
      case '403':
        if (_containsAny(data.toString().toLowerCase(), const <String>[
          'role',
          'permission',
          'not allowed',
        ])) {
          return InsufficientRoleFailure(rawError: e, stackTrace: st);
        }
        return ForbiddenFailure(rawError: e, stackTrace: st);
      case '404':
        return NotFoundFailure(rawError: e, stackTrace: st);
      case '405':
        return MethodNotAllowedFailure(rawError: e, stackTrace: st);
      case '406':
        return NotAcceptableFailure(rawError: e, stackTrace: st);
      case '407':
        return ProxyAuthenticationRequiredFailure(rawError: e, stackTrace: st);
      case '408':
        return ConnectionTimeoutFailure(
          message: 'Request timeout',
          rawError: e,
          stackTrace: st,
        );
      case '409':
        return ConflictFailure(rawError: e, stackTrace: st);
      case '410':
        return GoneFailure(rawError: e, stackTrace: st);
      case '411':
        return LengthRequiredFailure(rawError: e, stackTrace: st);
      case '412':
        return PreconditionFailedFailure(rawError: e, stackTrace: st);
      case '413':
        return PayloadTooLargeFailure(rawError: e, stackTrace: st);
      case '414':
        return UriTooLongFailure(rawError: e, stackTrace: st);
      case '415':
        return UnsupportedMediaTypeFailure(rawError: e, stackTrace: st);
      case '416':
        return RangeNotSatisfiableFailure(rawError: e, stackTrace: st);
      case '417':
        return ExpectationFailedFailure(rawError: e, stackTrace: st);
      case '421':
        return MisdirectedRequestFailure(rawError: e, stackTrace: st);
      case '422':
        return UnprocessableEntityFailure(rawError: e, stackTrace: st);
      case '424':
        return FailedDependencyFailure(rawError: e, stackTrace: st);
      case '423':
        return AccountLockedFailure(rawError: e, stackTrace: st);
      case '425':
        return TooEarlyFailure(rawError: e, stackTrace: st);
      case '426':
        return UpgradeRequiredFailure(rawError: e, stackTrace: st);
      case '428':
        return PreconditionRequiredFailure(rawError: e, stackTrace: st);
      case '429':
        return TooManyRequestsFailure(rawError: e, stackTrace: st);
      case '431':
        return RequestHeaderFieldsTooLargeFailure(rawError: e, stackTrace: st);
      case '451':
        return UnavailableForLegalReasonsFailure(rawError: e, stackTrace: st);
      case '499':
        return CancelledRequestFailure(rawError: e, stackTrace: st);
      case '500':
        return ServerFailure(
          message: 'Internal server error',
          code: '500',
          rawError: e,
          stackTrace: st,
        );
      case '502':
        return ServerFailure(
          message: 'Bad gateway',
          code: '502',
          rawError: e,
          stackTrace: st,
        );
      case '503':
        return ServiceUnavailableFailure(rawError: e, stackTrace: st);
      case '504':
        return ServerFailure(
          message: 'Gateway timeout',
          code: '504',
          rawError: e,
          stackTrace: st,
        );
      case '501':
        return HttpNotImplementedFailure(rawError: e, stackTrace: st);
      case '505':
        return HttpVersionNotSupportedFailure(rawError: e, stackTrace: st);
      case '506':
        return VariantAlsoNegotiatesFailure(rawError: e, stackTrace: st);
      case '507':
        return DiskFullFailure(rawError: e, stackTrace: st);
      case '508':
        return LoopDetectedFailure(rawError: e, stackTrace: st);
      case '509':
        return BandwidthLimitExceededFailure(rawError: e, stackTrace: st);
      case '510':
        return NotExtendedFailure(rawError: e, stackTrace: st);
      case '511':
        return NetworkAuthenticationRequiredFailure(
          rawError: e,
          stackTrace: st,
        );

      default:
        return DioFailure(
          message: e.message ?? 'Unexpected error',
          code: errorCode,
          rawError: e,
          stackTrace: st,
        );
    }
  }

  static String? _extractErrorCode(dynamic data) {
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
        return data['error']['code']?.toString();
      }
    }
    // Supabase error format
    // {
    //   "statusCode": "404",
    //   "error": "not_found",
    //   "message": "Object not found"
    // }
    if (data.containsKey('statusCode') &&
        data.containsKey('error') &&
        data.containsKey('message') &&
        data['error'] is String) {
      return data['statusCode']?.toString();
    }

    // Backend error format
    // {
    //   "errorCode": 404,
    //   "status": "Not_Found"
    //   "message": "Object not found"
    // }
    if (data.containsKey('errorCode') && data.containsKey('message')) {
      return data['errorCode']?.toString();
    }

    return null;
  }

  /// Maps SocketException to appropriate connectivity failure
  static Failure _fromSocketException(SocketException e, [StackTrace? st]) {
    final message = e.message.toLowerCase();
    final osErrorCode = e.osError?.errorCode;

    if (message.contains('failed host lookup') ||
        message.contains('getaddrinfo')) {
      return DnsResolutionFailure(rawError: e, stackTrace: st);
    }

    if (osErrorCode == 111 ||
        osErrorCode == 61 ||
        message.contains('connection refused')) {
      return ConnectionRefusedFailure(rawError: e, stackTrace: st);
    }

    if (osErrorCode == 101 ||
        osErrorCode == 51 ||
        osErrorCode == 113 ||
        osErrorCode == 65 ||
        message.contains('network is unreachable') ||
        message.contains('no route to host')) {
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
