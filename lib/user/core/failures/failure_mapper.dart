import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'error_mapper.dart';

import 'cache_failures/cache_exceptions.dart';
import 'format_failures/format_failure_mapper.dart';
import 'location_failures/location_failures.dart';
import 'network_failures/network_failure_mapper.dart';
import 'permission_failures/permission_exceptions.dart';
import 'permission_failures/permission_failure_mapper.dart';

import 'platform_failures/platform_failure_mapper.dart';
import 'timeout_failures/timeout_failure_mapper.dart';

class FailureMapper {
  static Failure fromObject(Object error, [StackTrace? st]) {
    if (error is Exception) {
      return _fromException(error, st);
    }

    if (error is Error) {
      return ErrorFailureMapper.fromDartError(error,st);
    }

    return UnknownFailure(rawError: error, stackTrace: st);
  }

  static Failure _fromException(Exception e, [StackTrace? st]) {
    if (e is DioException) {
      return NetworkFailureMapper.fromDioException(e, st);
    }

    if (e is KeyNotFoundException) {
      return CacheKeyNotFoundFailure(key: e.key,rawError: e, stackTrace: st);
    }

    if(e is LocationServiceDisabledException){
      return LocationServiceDisabledFailure(rawError: e, stackTrace: st);
    }

    if (e is FormatException) {
      return FormatFailureMapper.fromFormatException(e, st);
    }

    if(e is FileSystemException){
      return FormatFailureMapper.fromFileSystemException(e, st);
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
      return PermissionFailureMapper.fromPermissionException(e,e.permissionType, st);
    }

    if(e is PermissionPermanentlyDeniedBaseException){
      return PermissionFailureMapper.fromPermissionPermanentlyDeniedException(e,e.permissionType, st);
    }

    return UnknownFailure(rawError: e, stackTrace: st);
  }
}
