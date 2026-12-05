import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import 'cache_failures/cache_exceptions.dart';
import 'cache_failures/cache_failure_mapper.dart';
import 'error_failures/error_failure_mapper.dart';
import 'error_failures/exception_failures.dart';
import 'failure.dart';
import 'file_system_failures/file_system_failure_mapper.dart';
import 'format_failures/format_failure_mapper.dart';
import 'location_failures/location_failure_mapper.dart';
import 'network_failures/network_failure_mapper.dart';
import 'network_failures/socket/from_socket_exception.dart';
import 'permission_failures/permission_exceptions.dart';
import 'permission_failures/permission_failure_mapper.dart';
import 'platform_failures/platform_failure_mapper.dart';
import 'timeout_failures/timeout_failure_mapper.dart';

class FailureMapper {
  static Failure fromObject(Object error, [StackTrace? stackTrace]) {
    if (error is Failure) return error;

    if (error is Exception) {
      return fromException(error, stackTrace);
    }

    if (error is Error) {
      return ErrorFailureMapper.fromDartError(error, stackTrace);
    }

    return ThrownObjectFailure(rawError: error, stackTrace: stackTrace);
  }

  static Failure fromException(Exception error, [StackTrace? stackTrace]) {
    if (error is ProcessException) {
      return ErrorFailureMapper.fromProcessException(error, stackTrace);
    }

    if (error is SignalException) {
      return ErrorFailureMapper.fromSignalException(error, stackTrace);
    }

    if (error is IsolateSpawnException) {
      return ErrorFailureMapper.fromIsolateSpawnException(error, stackTrace);
    }

    if (error is DioException) {
      return NetworkFailureMapper.fromDioException(error, stackTrace);
    }

    if (error is SocketException) {
      return FromSocketException.fromSocketException(error, stackTrace);
    }

    if (error is CertificateException) {
      return NetworkFailureMapper.fromTlsException(error, stackTrace);
    }

    if (error is HandshakeException) {
      return NetworkFailureMapper.fromTlsException(error, stackTrace);
    }

    if (error is TlsException) {
      return NetworkFailureMapper.fromTlsException(error, stackTrace);
    }

    if (error is RedirectException) {
      return NetworkFailureMapper.fromRedirectException(error, stackTrace);
    }

    if (error is HttpException) {
      return NetworkFailureMapper.fromHttpException(error, stackTrace);
    }

    if (error is KeyNotFoundException) {
      return CacheFailureMapper.fromKeyNotFoundException(error, stackTrace);
    }

    if (error is LocationServiceDisabledException) {
      return LocationFailureMapper.fromLocationServiceDisabledException(
        error,
        stackTrace,
      );
    }

    if (error is FormatException) {
      return FormatFailureMapper.fromFormatException(error, stackTrace);
    }

    if (error is FileSystemException) {
      return FileSystemFailureMapper.fromFileSystemException(error, stackTrace);
    }

    if (error is PlatformException) {
      return PlatformFailureMapper.fromPlatformException(error, stackTrace);
    }

    if (error is MissingPluginException) {
      return PlatformFailureMapper.fromMissingPluginException(
        error,
        stackTrace,
      );
    }

    if (error is TimeoutException) {
      return TimeoutFailureMapper.fromTimeoutException(error, stackTrace);
    }

    if (error is IOException) {
      return IoFailure(
        message: error.toString(),
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    if (error is PermissionPermanentlyDeniedBaseException) {
      return PermissionFailureMapper.fromPermissionPermanentlyDeniedException(
        error,
        stackTrace,
      );
    }

    if (error is PermissionBaseException) {
      return PermissionFailureMapper.fromPermissionException(error, stackTrace);
    }

    return UnhandledExceptionFailure(
      message: error.toString(),
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
