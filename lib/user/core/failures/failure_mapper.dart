import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shopping/user/core/error/app_error.dart';

import 'argument_error_failure.dart';
import 'cache_failure_mapper.dart';
import 'database_failure_mapper.dart';
import 'firebase_failure_mapper.dart';
import 'format_failure_mapper.dart';
import 'network_failure_mapper.dart';
import 'out_of_memory_failure.dart';
import 'permission_failures.dart';
import 'platform_failure_mapper.dart';
import 'timeout_failure_mapper.dart';

class FailureMapper {
  static AppError fromObject(Object error, [StackTrace? st]) {
    if (error is Exception) return _fromException(error, st);

    if (error is OutOfMemoryError) {
      return OutOfMemoryFailure(raw: error, stackTrace: st);
    }
    if (error is StackOverflowError) {
      return StackOverflowFailure(raw: error, stackTrace: st);
    }
    if (error is ArgumentError) {
      return ArgumentErrorFailure(raw: error, stackTrace: st);
    }
    if (error is RangeError) {
      return IndexOutOfBoundsFailure(raw: error, stackTrace: st);
    }
    if (error is StateError) {
      return InvalidStateFailure(raw: error, stackTrace: st);
    }
    if (error is TypeError) {
      return TypeCastFailure(raw: error, stackTrace: st);
    }
    if (error is UnsupportedError) {
      return UnsupportedOperationFailure(raw: error, stackTrace: st);
    }
    if (error is ConcurrentModificationError) {
      return ConcurrentModificationFailure(raw: error, stackTrace: st);
    }

    return _appError(
      message: error.toString(),
      type: error.runtimeType.toString().toUpperCase(),
      raw: error,
      stackTrace: st,
      errorCategory: ErrorCategory.system,
    );
  }

  static AppError _fromException(Exception e, [StackTrace? st]) {
    if (e is DioException) return NetworkFailureMapper.fromDioException(e, st);
    if (e is AppFirebaseException) return FirebaseFailureMapper.fromFirebaseException(e, st);

    if(e is CacheException) {
      return CacheFailureMapper.fromCacheException(e, st);
    }

    if (e is DatabaseException) {
      return DatabaseFailureMapper.fromDatabaseException(e, st);
    }

    if (e is FileSystemException) return FormatFailureMapper.fromFileSystemException(e, st);

    if (e is FormatException) return FormatFailureMapper.fromFormatException(e, st);

    if (e is UnsupportedError) {
      return UnsupportedOperationFailure(raw: e, stackTrace: st);
    }

    if (e is PlatformException) return PlatformFailureMapper.fromPlatformException(e, st);

    if (e is MissingPluginException) return PlatformFailureMapper.fromMissingPluginException(e, st);

    if (e is TimeoutException) return TimeoutFailureMapper.fromTimeoutException(e, st);

    if (e is CameraPermissionException) {
      return CameraPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is GalleryPermissionException) {
      return GalleryPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is LocationPermissionException) {
      return LocationPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is MicrophonePermissionException) {
      return MicrophonePermissionFailure(raw: e, stackTrace: st);
    }
    if (e is NotificationPermissionException) {
      return NotificationPermissionFailure(raw: e, stackTrace: st);
    }
    if (e is BluetoothPermissionException) {
      return BluetoothPermissionFailure(raw: e, stackTrace: st);
    }

    if (e is KeyNotFoundException) return CacheFailureMapper.fromKeyNotFoundException(e, st);

    return _appError(
      message: e.toString(),
      type: e.runtimeType.toString().toUpperCase(),
      raw: e,
      stackTrace: st,
      errorCategory: ErrorCategory.programming,
    );
  }
  static AppError _appError({
    required String message,
    required String type,
    int? code,
    Object? raw,
    StackTrace? stackTrace,
    required ErrorCategory errorCategory,
  }) {
    return AppError(
      message: message,
      type: type,
      code: code,
      raw: raw,
      stackTrace: stackTrace,
      errorCategory: errorCategory,
    );
  }
}
