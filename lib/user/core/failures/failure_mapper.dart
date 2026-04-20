import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';

import 'exceptions.dart';
import 'failures.dart';

/// Maps between [Exception]/[Error] objects and [Failure] domain objects.
///
/// • [fromException] — converts any exception to the most specific [Failure].
/// • [fromObject]   — like [fromException] but also handles [Error] descendants.
/// • [toException] — converts a [Failure] back into a corresponding [Exception].
class FailureMapper {
  // ─────────────────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────────────────

  static RequestOptions _ro() => RequestOptions(path: '');

  // ─────────────────────────────────────────────────────────────────────────
  // Object → Failure  (catches both Exception and Error)
  // ─────────────────────────────────────────────────────────────────────────

  /// Converts any [Object] thrown (Exception or Error) into a [Failure].
  /// Prefer calling this from your top-level catch blocks:
  /// ```dart
  /// } catch (e, st) {
  ///   return Left(FailureMapper.fromObject(e, st));
  /// }
  /// ```
  static Failure fromObject(Object e, [StackTrace? st]) {
    if (e is Exception) return _fromException(e, st);

    // Dart Errors
    if (e is OutOfMemoryError) {
      return const OutOfMemoryFailure();
    }
    if (e is StackOverflowError) {
      return const UnknownFailure('Stack overflow error');
    }
    if (e is ArgumentError) {
      return ArgumentErrorFailure(e.message?.toString() ?? 'Invalid argument');
    }
    if (e is RangeError) {
      return IndexOutOfBoundsFailure(e.message?.toString() ?? 'Range error');
    }
    if (e is StateError) {
      return InvalidStateFailure(e.message);
    }
    if (e is TypeError) {
      return TypeCastFailure(e.toString());
    }
    if (e is UnsupportedError) {
      return ArgumentErrorFailure(e.message ?? 'Unsupported operation');
    }
    if (e is ConcurrentModificationError) {
      return const InvalidStateFailure('Concurrent modification error');
    }

    return UnknownFailure(e.toString(), originalException: e, stackTrace: st);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Exception → Failure
  // ─────────────────────────────────────────────────────────────────────────

  /// Converts a known [Exception] into the most specific [Failure] available.
  static Failure _fromException(Exception e, [StackTrace? st]) {
    // ── Dio / HTTP ──────────────────────────────────────────────────────────
    if (e is DioException) {
      return _fromDioException(e, st);
    }

    // ── Firebase (custom) ───────────────────────────────────────────────────
    if (e is AppFirebaseException) {
      return _fromFirebaseException(e, st);
    }

    // ── Database ────────────────────────────────────────────────────────────
    if (e is DatabaseException) {
      return DatabaseFailure(e.message, originalException: e, stackTrace: st);
    }

    // ── File system ─────────────────────────────────────────────────────────
    if (e is FileSystemException) {
      return _fromFileSystemException(e, st);
    }

    // ── Format ──────────────────────────────────────────────────────────────
    if (e is FormatException) {
      return JsonParseFailure(e.message);
    }

    // ── Platform ────────────────────────────────────────────────────────────
    if (e is PlatformException) {
      return _fromPlatformException(e, st);
    }

    if (e is MissingPluginException) {
      return MissingPluginFailure(e.message ?? 'Plugin not registered');
    }

    // ── Timeout ─────────────────────────────────────────────────────────────
    if (e is TimeoutException) {
      return TimeoutFailure(e.message ?? 'Operation timed out', duration: e.duration, originalException: e, stackTrace: st);
    }

    // ── Permissions ──────────────────────────────────────────────────────────
    if (e is CameraPermissionException) {
      return CameraPermissionFailure();
    }
    if (e is GalleryPermissionException) {
      return GalleryPermissionFailure();
    }
    if (e is LocationPermissionException) {
      return LocationPermissionFailure();
    }
    if (e is MicrophonePermissionException) {
      return MicrophonePermissionFailure();
    }
    if (e is NotificationPermissionException) {
      return NotificationPermissionFailure();
    }
    if (e is BluetoothPermissionException) {
      return BluetoothPermissionFailure();
    }

    // ── Key not found ────────────────────────────────────────────────────────
    if (e is KeyNotFoundException) {
      return CacheKeyNotFoundFailure(e.message);
    }

    // ── Fallback ─────────────────────────────────────────────────────────────
    return UnknownFailure(e.toString(), originalException: e, stackTrace: st);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Failure → Exception
  // ─────────────────────────────────────────────────────────────────────────

  /// Converts a [Failure] back into a corresponding [Exception].
  /// Useful when a lower layer expects exceptions rather than failures.
  static Exception toException(Failure failure) {
    // ── Database ─────────────────────────────────────────────────────────────
    if (failure is DatabaseConstraintFailure) {
      return DatabaseException('Constraint violation: ${failure.message}');
    }
    if (failure is DatabaseFailure) {
      return DatabaseException(failure.message);
    }

    // ── File system ──────────────────────────────────────────────────────────
    if (failure is FileSystemFailure) {
      return FileSystemException(failure.message);
    }

    // ── Format ───────────────────────────────────────────────────────────────
    if (failure is FormatFailure) {
      return FormatException(failure.message);
    }

    // ── Platform ─────────────────────────────────────────────────────────────
    if (failure is MissingPluginFailure) {
      return MissingPluginException(failure.message);
    }
    if (failure is PlatformFailure) {
      return PlatformException(message: failure.message, code: failure.code ?? '');
    }

    // ── Timeout ──────────────────────────────────────────────────────────────
    if (failure is TimeoutFailure) {
      return TimeoutException(failure.message, failure.duration);
    }

    // ── Cache / Key not found ─────────────────────────────────────────────────
    if (failure is CacheKeyNotFoundFailure) {
      return KeyNotFoundException(failure.message);
    }

    // ── Permissions ───────────────────────────────────────────────────────────
    if (failure is CameraPermissionFailure) {
      return CameraPermissionException(failure.message);
    }
    if (failure is GalleryPermissionFailure) {
      return GalleryPermissionException(failure.message);
    }
    if (failure is LocationPermissionFailure) {
      return LocationPermissionException(failure.message);
    }
    if (failure is MicrophonePermissionFailure) {
      return MicrophonePermissionException(failure.message);
    }
    if (failure is NotificationPermissionFailure) {
      return NotificationPermissionException(failure.message);
    }
    if (failure is BluetoothPermissionFailure) {
      return BluetoothPermissionException(failure.message);
    }

    // ── Dio / HTTP ────────────────────────────────────────────────────────────
    if (failure is CancelledRequestFailure) {
      return DioException(
        type: DioExceptionType.cancel,
        message: failure.message,
        requestOptions: _ro(),
        error: failure,
        response: Response(
          requestOptions: _ro(),
          statusCode: 499, // 🔥 unofficial but widely used for client cancel
          statusMessage: 'Client Closed Request',
          data: {
            'error': {
              'code': 499,
              'status': 'CANCELLED',
              'message': failure.message,
            }
          },
        ),
      );
    }
    if (failure is ConnectionTimeoutFailure) {
      return DioException(
        type: DioExceptionType.connectionTimeout,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 408,
          statusMessage: 'Request Timeout',
          data: {
            'error': {
              'code': 408,
              'status': 'CONNECTION_TIMEOUT',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is BadCertificateFailure) {
      return DioException(
        type: DioExceptionType.badCertificate,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 495,
          statusMessage: 'SSL Certificate Error',
          data: {
            'error': {
              'code': 495,
              'status': 'BAD_CERTIFICATE',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is NoInternetConnectionFailure) {
      return DioException(
        type: DioExceptionType.connectionError,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 503,
          statusMessage: 'Service Unavailable',
          data: {
            'error': {
              'code': 503,
              'status': 'NO_INTERNET_CONNECTION',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is UnauthorizedFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 401,
          statusMessage: 'Unauthorized',
          data: {
            'error': {
              'code': 401,
              'status': 'UNAUTHORIZED',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is ForbiddenFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 403,
          statusMessage: 'Forbidden',
          data: {
            'error': {
              'code': 403,
              'status': 'FORBIDDEN',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is NotFoundFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 404,
          statusMessage: 'Not Found',
          data: {
            'error': {
              'code': 404,
              'status': 'NOT_FOUND',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is ConflictFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 409,
          statusMessage: 'Conflict',
          data: {
            'error': {
              'code': 409,
              'status': 'ALREADY_EXISTS',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is TooManyRequestsFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 429,
          statusMessage: 'Too Many Requests',
          data: {
            'error': {
              'code': 429,
              'status': 'TOO_MANY_REQUESTS',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is ServiceUnavailableFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 503,
          statusMessage: 'Service Unavailable',
          data: {
            'error': {
              'code': 503,
              'status': 'SERVICE_UNAVAILABLE',
              'message': failure.message,
            },
          },
        ),
      );
    }
    if (failure is ServerFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: failure.statusCode ?? 500,
          statusMessage: 'Server Error',
          data: {
            'error': {
              'code': failure.statusCode ?? 500,
              'status': 'SERVER_ERROR',
              'message': failure.message,
            },
          },
        ),
      );
    }

    // Preserve Firestore identity when lower layers throw exceptions again.
    if (failure is FirestoreNotFoundFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 404,
          statusMessage: 'Not Found',
          data: {
            'error': {
              'code': 404,
              'status': 'NOT_FOUND',
              'message': failure.firebaseCode,
            },
          },
        ),
      );
    }
    if (failure is FirestoreAlreadyExistsFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 409,
          statusMessage: 'Conflict',
          data: {
            'error': {
              'code': 409,
              'status': 'ALREADY_EXISTS',
              'message': failure.firebaseCode,
            },
          },
        ),
      );
    }
    if (failure is FirestorePermissionFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 403,
          statusMessage: 'Forbidden',
          data: {
            'error': {
              'code': 403,
              'status': 'PERMISSION_DENIED',
              'message': failure.firebaseCode,
            },
          },
        ),
      );
    }

    if (failure is DioFailure) {
      if (failure.statusCode != null) {
        return DioException(
          type: DioExceptionType.badResponse,
          message: failure.message,
          requestOptions: _ro(),
          response: Response(
            requestOptions: _ro(),
            statusCode: failure.statusCode,
            statusMessage: 'Dio Error',
            data: {
              'error': {
                'code': failure.statusCode,
                'status': 'DIO_FAILURE',
                'message': failure.message,
              },
            },
          ),
        );
      }

      return DioException(
        type: DioExceptionType.unknown,
        message: failure.message,
        requestOptions: _ro(),
      );
    }

    // ── Firebase ──────────────────────────────────────────────────────────────
    if (failure is FirebaseFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 400,
          statusMessage: 'Firebase Error',
          data: {
            'error': {
              'code': 400,
              'status': 'FIREBASE_ERROR',
              'message': failure.firebaseCode,
            },
          },
        ),
      );
    }

    // ── Auth ──────────────────────────────────────────────────────────────────
    if (failure is AuthFailure) {
      return Exception('${failure.code ?? 'AUTH_FAILURE'}: ${failure.message}');
    }

    // ── Validation ────────────────────────────────────────────────────────────
    if (failure is ValidationFailure) {
      return FormatException(failure.message, failure.field);
    }

    // ── Cache ─────────────────────────────────────────────────────────────────
    if (failure is CacheKeyNotFoundFailure) {
      return KeyNotFoundException(failure.key ?? failure.message);
    }
    if (failure is CacheFailure) {
      return Exception('${failure.code ?? 'CACHE_FAILURE'}: ${failure.message}');
    }

    // ── Location ──────────────────────────────────────────────────────────────
    if (failure is LocationFailure) {
      return Exception('${failure.code ?? 'LOCATION_FAILURE'}: ${failure.message}');
    }

    // ── Media ─────────────────────────────────────────────────────────────────
    if (failure is MediaFailure) {
      return Exception('${failure.code ?? 'MEDIA_FAILURE'}: ${failure.message}');
    }

    return Exception(failure.message);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Private helpers
  // ─────────────────────────────────────────────────────────────────────────

  static Failure _fromDioException(DioException e, StackTrace? st) {
    switch (e.type) {
      case DioExceptionType.connectionError:
        if (e.error is SocketException) {
          return _fromSocketException(e.error as SocketException, st);
        }
        return const NoInternetConnectionFailure();

      case DioExceptionType.cancel:
        return const CancelledRequestFailure();

      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
        return const ConnectionTimeoutFailure();

      case DioExceptionType.badCertificate:
        return const BadCertificateFailure();

      case DioExceptionType.badResponse:
        return _fromDioBadResponse(e, st);

      default:
        return NetworkFailure(e.message ?? 'Unexpected network error', originalException: e, stackTrace: st);
    }
  }

  static Failure _fromDioBadResponse(DioException e, StackTrace? st) {
    final response = e.response;
    final status = response?.statusCode;
    final data = response?.data;

    // HTML response — usually means the request was blocked by a proxy/firewall
    if (data is String && data.contains('<html')) {
      return const ServiceBlockedFailure();
    }

    // Firebase REST API error envelope
    if (data is Map && data['error'] is Map) {
      final errorMap = Map<String, dynamic>.from(data['error'] as Map);
      final String rawMessage = errorMap['message']?.toString() ?? '';
      final String normalizedStatus = (errorMap['status']?.toString() ?? '').trim().toUpperCase();
      final String normalizedMessage = rawMessage.trim().toLowerCase();
      final int? numericCode = errorMap['code'] is int ? errorMap['code'] as int : int.tryParse(errorMap['code']?.toString() ?? '');

      // Firestore REST can report error identity through status/code/message.
      if (normalizedStatus == 'NOT_FOUND' || numericCode == 404 || normalizedMessage == 'not-found' || normalizedMessage == 'not_found' || normalizedMessage.contains('not found')) {
        return const FirestoreNotFoundFailure();
      }
      if (normalizedStatus == 'ALREADY_EXISTS' || numericCode == 409) {
        return const FirestoreAlreadyExistsFailure();
      }
      if (normalizedStatus == 'PERMISSION_DENIED' || numericCode == 403) {
        return const FirestorePermissionFailure();
      }
      if (normalizedStatus == 'UNAVAILABLE' || numericCode == 503) {
        return const FirestoreUnavailableFailure();
      }
      if (normalizedStatus == 'DEADLINE_EXCEEDED' || numericCode == 504) {
        return const FirestoreDeadlineExceededFailure();
      }
      if (normalizedStatus == 'RESOURCE_EXHAUSTED' || numericCode == 429) {
        return const FirestoreResourceExhaustedFailure();
      }

      return FirebaseFailure(_firebaseMessage(rawMessage), firebaseCode: rawMessage, originalException: e, stackTrace: st);
    }

    // Standard HTTP status codes
    switch (status) {
      case 400:
        return const BadRequestFailure();
      case 401:
        return const UnauthorizedFailure();
      case 403:
        return const ForbiddenFailure();
      case 404:
        return const NotFoundFailure();
      case 408:
        return const ConnectionTimeoutFailure('Request timeout');
      case 409:
        return const ConflictFailure();
      case 413:
        return const PayloadTooLargeFailure();
      case 415:
        return const UnsupportedMediaTypeFailure();
      case 422:
        return const UnprocessableEntityFailure();
      case 429:
        return const TooManyRequestsFailure();
      case 500:
        return ServerFailure('Internal server error', statusCode: 500, originalException: e, stackTrace: st);
      case 502:
        return ServerFailure('Bad gateway', statusCode: 502, originalException: e, stackTrace: st);
      case 503:
        return const ServiceUnavailableFailure();
      case 504:
        return ServerFailure('Gateway timeout', statusCode: 504, originalException: e, stackTrace: st);
      default:
        if (status != null) {
          if (status >= 500) {
            return ServerFailure('Server error', statusCode: status, originalException: e, stackTrace: st);
          }
          return NetworkFailure('HTTP error $status', originalException: e, stackTrace: st);
        }
        return const InvalidResponseFailure();
    }
  }

  static Failure _fromFileSystemException(FileSystemException e, StackTrace? st) {
    final msg = e.message.toLowerCase();
    if (msg.contains('permission') || msg.contains('access denied')) {
      return FilePermissionDeniedFailure(e.message);
    }
    if (msg.contains('no space') || msg.contains('disk full')) {
      return const DiskFullFailure();
    }
    if (msg.contains('not found') || msg.contains('no such file')) {
      return FileNotFoundFailure(e.message);
    }
    return FileSystemFailure(e.message, originalException: e, stackTrace: st);
  }

  static Failure _fromPlatformException(PlatformException e, StackTrace? st) {
    if (e is MissingPluginException) {
      return MissingPluginFailure(e.message ?? 'Plugin not registered');
    }
    return PlatformFailure(e.message ?? 'Platform error', code: e.code, originalException: e, stackTrace: st);
  }

  static Failure _fromFirebaseException(AppFirebaseException e, StackTrace? st) {
    final code = e.firebaseCode ?? '';

    switch (code) {
      // ── Auth ──────────────────────────────────────────────────────────────
      case 'EMAIL_EXISTS':
      case 'email-already-in-use':
        return const EmailAlreadyInUseFailure();
      case 'WEAK_PASSWORD':
      case 'weak-password':
        return const WeakPasswordFailure();
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'invalid-credential':
        return const InvalidCredentialFailure();
      case 'USER_DISABLED':
      case 'user-disabled':
        return const FirebaseUserDisabledFailure();
      case 'EMAIL_NOT_FOUND':
      case 'user-not-found':
        return const FirebaseUserNotFoundFailure();
      case 'TOKEN_EXPIRED':
      case 'id-token-expired':
        return const FirebaseTokenExpiredFailure();
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
      case 'too-many-requests':
        return const FirebaseTooManyRequestsFailure();
      case 'OPERATION_NOT_ALLOWED':
      case 'operation-not-allowed':
        return const FirebaseOperationNotAllowedFailure();
      // ── Firestore ─────────────────────────────────────────────────────────
      case 'PERMISSION_DENIED':
      case 'permission-denied':
        return const FirestorePermissionFailure();
      case 'NOT_FOUND':
      case 'not-found':
        return const FirestoreNotFoundFailure();
      case 'ALREADY_EXISTS':
      case 'already-exists':
        return const FirestoreAlreadyExistsFailure();
      case 'UNAVAILABLE':
      case 'unavailable':
        return const FirestoreUnavailableFailure();
      case 'DEADLINE_EXCEEDED':
      case 'deadline-exceeded':
        return const FirestoreDeadlineExceededFailure();
      case 'RESOURCE_EXHAUSTED':
      case 'resource-exhausted':
        return const FirestoreResourceExhaustedFailure();
      // ── Storage ───────────────────────────────────────────────────────────
      case 'STORAGE_OBJECT_NOT_FOUND':
      case 'object-not-found':
        return const StorageObjectNotFoundFailure();
      case 'STORAGE_UNAUTHORIZED':
      case 'unauthorized':
        return const StorageUnauthorizedFailure();
      case 'STORAGE_QUOTA_EXCEEDED':
      case 'quota-exceeded':
        return const StorageQuotaExceededFailure();
      case 'STORAGE_RETRY_LIMIT_EXCEEDED':
      case 'retry-limit-exceeded':
        return const StorageRetryLimitExceededFailure();
      // ── Fallback ──────────────────────────────────────────────────────────
      default:
        return FirebaseFailure(_firebaseMessage(code), firebaseCode: code, originalException: e, stackTrace: st);
    }
  }

  static Failure _fromSocketException(SocketException e, [StackTrace? st]) {
    final message = e.message.toLowerCase();
    final osErrorCode = e.osError?.errorCode;

    // DNS failure (Failed host lookup)
    if (message.contains('failed host lookup') || message.contains('getaddrinfo')) {
      return DnsResolutionFailure(e.message);
    }

    // Connection refused
    if (osErrorCode == 111 || osErrorCode == 61 || message.contains('connection refused')) {
      return ConnectionRefusedFailure(e.message);
    }

    // Network unreachable / No route to host
    if (osErrorCode == 101 || osErrorCode == 51 || osErrorCode == 113 || osErrorCode == 65 || message.contains('network is unreachable') || message.contains('no route to host')) {
      return NetworkUnavailableFailure(e.message);
    }

    // Default fallback for connection errors
    return NoInternetConnectionFailure(e.message);
  }

  // ─────────────────────────────────────────────────────────────────────────
  // Firebase error code → human-readable message
  // ─────────────────────────────────────────────────────────────────────────

  static String _firebaseMessage(String code) {
    switch (code) {
      // Auth
      case 'EMAIL_EXISTS':
      case 'email-already-in-use':
        return 'Email already in use';
      case 'OPERATION_NOT_ALLOWED':
      case 'operation-not-allowed':
        return 'This sign-in method is not enabled';
      case 'TOO_MANY_ATTEMPTS_TRY_LATER':
      case 'too-many-requests':
        return 'Too many attempts — please try again later';
      case 'EMAIL_NOT_FOUND':
      case 'user-not-found':
        return 'No account found for this email';
      case 'INVALID_PASSWORD':
      case 'wrong-password':
        return 'Incorrect password';
      case 'USER_DISABLED':
      case 'user-disabled':
        return 'This account has been disabled';
      case 'INVALID_ID_TOKEN':
      case 'invalid-id-token':
        return 'Session is invalid — please log in again';
      case 'TOKEN_EXPIRED':
      case 'id-token-expired':
        return 'Session expired — please log in again';
      case 'INVALID_REFRESH_TOKEN':
      case 'invalid-refresh-token':
        return 'Login session is no longer valid';
      case 'INVALID_LOGIN_CREDENTIALS':
      case 'invalid-credential':
        return 'Invalid username or password';
      case 'WEAK_PASSWORD':
      case 'weak-password':
        return 'Password is too weak';
      case 'MISSING_EMAIL':
      case 'missing-email':
        return 'Email address is required';
      case 'INVALID_EMAIL':
      case 'invalid-email':
        return 'Invalid email address';
      case 'requires-recent-login':
        return 'Please log in again to perform this action';
      case 'account-exists-with-different-credential':
        return 'An account already exists with a different sign-in method';
      case 'credential-already-in-use':
        return 'This credential is already linked to another account';
      case 'network-request-failed':
        return 'Network error — check your connection';
      case 'app-not-authorized':
        return 'This app is not authorized to use Firebase';

      // Firestore
      case 'ALREADY_EXISTS':
      case 'already-exists':
        return 'Document already exists';
      case 'NOT_FOUND':
      case 'not-found':
        return 'Document not found';
      case 'PERMISSION_DENIED':
      case 'permission-denied':
        return 'Permission denied';
      case 'UNAVAILABLE':
      case 'unavailable':
        return 'Service temporarily unavailable';
      case 'DEADLINE_EXCEEDED':
      case 'deadline-exceeded':
        return 'Operation timed out';
      case 'RESOURCE_EXHAUSTED':
      case 'resource-exhausted':
        return 'Quota exceeded';
      case 'CANCELLED':
      case 'cancelled':
        return 'Operation was cancelled';
      case 'ABORTED':
      case 'aborted':
        return 'Operation aborted due to a conflict';
      case 'INTERNAL':
      case 'internal':
        return 'An internal server error occurred';
      case 'UNAUTHENTICATED':
      case 'unauthenticated':
        return 'Authentication required';
      case 'DATA_LOSS':
      case 'data-loss':
        return 'Data loss or corruption detected';

      // Storage
      case 'STORAGE_OBJECT_NOT_FOUND':
      case 'object-not-found':
        return 'File not found in storage';
      case 'STORAGE_UNAUTHORIZED':
      case 'unauthorized':
        return 'Not authorized to access this file';
      case 'STORAGE_QUOTA_EXCEEDED':
      case 'quota-exceeded':
        return 'Storage quota exceeded';
      case 'STORAGE_RETRY_LIMIT_EXCEEDED':
      case 'retry-limit-exceeded':
        return 'Upload failed after too many retries';

      default:
        return 'Firebase error';
    }
  }
}
