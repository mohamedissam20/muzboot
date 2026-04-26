import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'error_mapper.dart';

import 'cache_failures/cache_exceptions.dart';
import 'cache_failures/cache_failure_mapper.dart';
import 'database_failures/database_exceptions.dart';
import 'database_failures/database_failure_mapper.dart';
import 'firebase_failures/firebase_exceptions.dart';
import 'firebase_failures/firebase_failure_mapper.dart';
import 'format_failures/format_failure_mapper.dart';
import 'network_failures/network_failure_mapper.dart';
import 'permission_failures/permission_exceptions.dart';
import 'permission_failures/permission_failure_mapper.dart';

import 'platform_failures/platform_failure_mapper.dart';
import 'timeout_failures/timeout_failure_mapper.dart';

class FailureMapper {
  static AppError fromObject(Object error, [StackTrace? st]) {
    if (error is Exception) {
      return _fromException(error, st);
    }

    if (error is Error) {
      return ErrorFailureMapper.fromDartError(error, st);
    }

    return AppError(
      message: error.toString(),
      type: error.runtimeType.toString().toUpperCase(),
      raw: error,
      stackTrace: st,
      errorCategory: ErrorCategory.system,
    );
  }

  static AppError _fromException(Exception e, [StackTrace? st]) {
    if (e is DioException) {
      return NetworkFailureMapper.fromDioException(e, st);
    }

    if (e is AppFirebaseException) {
      return FirebaseFailureMapper.fromFirebaseException(e, st);
    }

    if (e is CacheException) {
      return CacheFailureMapper.fromCacheException(e, st);
    }

    if (e is KeyNotFoundException) {
      return CacheFailureMapper.fromKeyNotFoundException(e, st);
    }

    if (e is DatabaseException) {
      return DatabaseFailureMapper.fromDatabaseException(e, st);
    }

    if (e is FileSystemException) {
      return FormatFailureMapper.fromFileSystemException(e, st);
    }

    if (e is FormatException) {
      return FormatFailureMapper.fromFormatException(e, st);
    }

    if (e is PlatformException) {
      return PlatformFailureMapper.fromPlatformException(e, st);
    }

    if (e is MissingPluginException) {
      return PlatformFailureMapper.fromMissingPluginException(e, st);
    }

    if (e is TimeoutException) {
      return TimeoutFailureMapper.fromTimeoutException(e, st);
    }

    if (e is PermissionBaseException) {
      return PermissionFailureMapper.fromPermissionException(e, st);
    }

    return AppError(
      message: e.toString(),
      type: e.runtimeType.toString().toUpperCase(),
      raw: e,
      stackTrace: st,
      errorCategory: ErrorCategory.programming,
    );
  }
}
