import 'package:dio/dio.dart';

import '../../failure.dart';
import '../../resource_failures/resource_failures.dart';
import '../http/client_error_failures.dart';
import '../http/from_http_status.dart';
import '../network_transport_failures.dart';

class FromBadResponse {
  static Failure fromDioException(
    DioException error, [
    StackTrace? stackTrace,
  ]) {
    final Response<dynamic>? response = error.response;
    final int? statusCode = response?.statusCode;

    if (response == null || statusCode == null) {
      return InvalidResponseFailure(
        message: error.message ?? 'The server returned an invalid response',
        rawError: error,
        stackTrace: stackTrace,
      );
    }

    final Object? data = response.data;
    final String? responseCode = codeFromData(data);
    final String? responseMessage = messageFromData(data);
    final Failure? applicationFailure = failureFromApplicationCode(
      httpStatusCode: statusCode,
      responseCode: responseCode,
      responseMessage: responseMessage,
      rawError: error,
      stackTrace: stackTrace,
    );

    if (applicationFailure != null) return applicationFailure;

    return FromHttpStatus.fromStatusCode(
      statusCode: statusCode,
      rawError: error,
      stackTrace: stackTrace,
      message: responseMessage,
      responseCode: responseCode,
    );
  }

  static Failure? failureFromApplicationCode({
    required int httpStatusCode,
    required String? responseCode,
    required String? responseMessage,
    required Object rawError,
    StackTrace? stackTrace,
  }) {
    if (httpStatusCode < 400 || httpStatusCode >= 500 || responseCode == null) {
      return null;
    }

    final String normalizedCode = responseCode
        .trim()
        .toLowerCase()
        .replaceAll('-', '_')
        .replaceAll(' ', '_');
    final String message =
        responseMessage ?? 'The request could not be completed';
    // These are app-level codes. Unknown or vendor-specific codes use the HTTP status.
    switch (normalizedCode) {
      case 'not_found':
        return NotFoundFailure(
          message: message,
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      case 'rate_limit_exceeded':
        return TooManyRequestsFailure(
          message: message,
          code: responseCode,
          rawError: rawError,
          stackTrace: stackTrace,
        );
      default:
        return null;
    }
  }

  static String? codeFromData(Object? data) {
    if (data is! Map) return null;

    final Object? error = data['error'];
    if (error is Map) {
      final Object? nestedCode =
          error['code'] ?? error['error_code'] ?? error['errorCode'];
      final String? code = nonEmptyString(nestedCode);
      if (code != null) return code;
    }

    final Object? directCode =
        data['code'] ?? data['error_code'] ?? data['errorCode'];
    final String? code = nonEmptyString(directCode);
    if (code != null) return code;

    return nonEmptyString(error);
  }

  static String? messageFromData(Object? data) {
    if (data is String) {
      final String message = data.trim();
      if (message.isEmpty || isHtmlDocument(message)) return null;
      return message;
    }

    if (data is! Map) return null;

    final Object? error = data['error'];
    if (error is Map) {
      final String? nestedMessage = nonEmptyString(
        error['message'] ?? error['detail'] ?? error['details'],
      );
      if (nestedMessage != null) return nestedMessage;
    }

    final String? directMessage = nonEmptyString(
      data['message'] ?? data['detail'] ?? data['details'],
    );
    if (directMessage != null) return directMessage;

    return nonEmptyString(error);
  }

  static String? nonEmptyString(Object? value) {
    if (value is! String && value is! num) return null;
    final String text = value.toString().trim();
    if (text.isEmpty) return null;
    return text;
  }

  static bool isHtmlDocument(String value) {
    final String normalizedValue = value.toLowerCase();
    return normalizedValue.contains('<html') ||
        normalizedValue.contains('<!doctype html');
  }
}
