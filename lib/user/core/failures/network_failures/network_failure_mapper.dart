import 'dart:io';

import 'package:dio/dio.dart';

import '../failure.dart';
import '../timeout_failures/timeout_failures.dart';
import 'bad_response/from_bad_response.dart';
import 'network_transport_failures.dart';
import 'socket/from_socket_exception.dart';

class NetworkFailureMapper {
  static Failure fromDioException(
    DioException error, [
    StackTrace? stackTrace,
  ]) {
    if (error.error is Failure) return error.error as Failure;

    switch (error.type) {
      case DioExceptionType.connectionError:
        if (error.error is SocketException) {
          return FromSocketException.fromSocketException(
            error.error as SocketException,
            stackTrace,
          );
        }
        return NetworkRequestFailure(
          message: error.message ?? 'The network connection failed',
          rawError: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.cancel:
        return CancelledRequestFailure(rawError: error, stackTrace: stackTrace);
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.transformTimeout:
        return ConnectionTimeoutFailure(
          message: error.message ?? 'Network request timed out',
          rawError: error,
          stackTrace: stackTrace,
        );
      case DioExceptionType.badCertificate:
        return BadCertificateFailure(rawError: error, stackTrace: stackTrace);
      case DioExceptionType.badResponse:
        return FromBadResponse.fromDioException(error, stackTrace);
      case DioExceptionType.unknown:
        return NetworkRequestFailure(
          message: error.message ?? 'The network request failed',
          rawError: error,
          stackTrace: stackTrace,
        );
    }
  }

  static Failure fromTlsException(
    TlsException error, [
    StackTrace? stackTrace,
  ]) {
    final String? message = error.message.isEmpty ? null : error.message;
    if (error is CertificateException) {
      return BadCertificateFailure(
        message: message ?? 'The server certificate is invalid',
        rawError: error,
        stackTrace: stackTrace,
      );
    }
    return SslHandshakeFailure(
      message: message ?? 'A secure connection could not be established',
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromHttpException(
    HttpException error, [
    StackTrace? stackTrace,
  ]) {
    return InvalidResponseFailure(
      message: error.message.isEmpty
          ? 'The server returned an invalid HTTP response'
          : error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }

  static Failure fromRedirectException(
    RedirectException error, [
    StackTrace? stackTrace,
  ]) {
    return RedirectFailure(
      message: error.message.isEmpty ? 'Too many redirects' : error.message,
      rawError: error,
      stackTrace: stackTrace,
    );
  }
}
