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

    final String? directErrorCode = nonEmptyString(
      data['error_code'] ?? data['errorCode'],
    );
    if (directErrorCode != null) return directErrorCode;

    final Object? error = data['error'];
    if (error is Map) {
      final Object? nestedCode =
          error['error_code'] ?? error['errorCode'] ?? error['code'];
      if (nestedCode is String) {
        final String? code = nonEmptyString(nestedCode);
        if (code != null) return code;
      }
    }

    final Object? directCode = data['code'];
    if (directCode is String) {
      final String? code = nonEmptyString(directCode);
      if (code != null && int.tryParse(code) == null) return code;
    }

    final String? fallbackErrorCode = nonEmptyString(error);
    if (fallbackErrorCode != null && !fallbackErrorCode.contains(' ')) {
      return fallbackErrorCode;
    }

    return null;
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
        error['message'] ??
            error['msg'] ??
            error['error_description'] ??
            error['detail'] ??
            error['details'],
      );
      if (nestedMessage != null) return nestedMessage;
    }

    final String? directMessage = nonEmptyString(
      data['message'] ??
          data['msg'] ??
          data['error_description'] ??
          data['detail'] ??
          data['details'],
    );
    if (directMessage != null) return directMessage;

    final String? validationMessages = validationMessagesFromData(
      data['errors'],
    );
    if (validationMessages != null) return validationMessages;

    final Object? weakPassword = data['weak_password'];
    if (weakPassword is Map) {
      final String? weakPasswordMessage = nonEmptyString(
        weakPassword['message'] ?? weakPassword['msg'],
      );
      if (weakPasswordMessage != null) return weakPasswordMessage;

      final Object? reasons = weakPassword['reasons'];
      if (reasons is List) {
        final List<String> reasonMessages = <String>[];
        for (final Object? reason in reasons) {
          if (reason == 'length') {
            reasonMessages.add(
              'The password does not meet the minimum length requirement.',
            );
          } else if (reason == 'characters') {
            reasonMessages.add(
              'The password does not include all required character types.',
            );
          } else if (reason == 'pwned') {
            reasonMessages.add(
              'This password has appeared in known data breaches. Choose a different password.',
            );
          }
        }
        if (reasonMessages.isNotEmpty) return reasonMessages.join(' ');
      }
    }

    final String? fallbackError = nonEmptyString(error);
    if (fallbackError != null && fallbackError.contains(' ')) {
      return fallbackError;
    }

    return null;
  }

  static String? validationMessagesFromData(Object? errors) {
    if (errors is List) {
      final List<String> messages = <String>[];
      for (final Object? error in errors) {
        if (error is Map) {
          final String? message = nonEmptyString(
            error['message'] ?? error['msg'] ?? error['detail'],
          );
          if (message != null) messages.add(message);
        } else {
          final String? message = nonEmptyString(error);
          if (message != null) messages.add(message);
        }
      }
      if (messages.isNotEmpty) return messages.join(' ');
    }

    if (errors is Map) {
      final Map<Object?, Object?> errorsMap = Map<Object?, Object?>.from(
        errors,
      );
      final List<String> messages = <String>[];
      for (final Object? fieldName in errorsMap.keys) {
        final Object? fieldErrors = errorsMap[fieldName];
        if (fieldErrors is List) {
          for (final Object? fieldError in fieldErrors) {
            final String? message = nonEmptyString(fieldError);
            if (message != null) {
              messages.add('$fieldName: $message');
            }
          }
        } else {
          final String? message = nonEmptyString(fieldErrors);
          if (message != null) messages.add('$fieldName: $message');
        }
      }
      if (messages.isNotEmpty) return messages.join(' ');
    }

    return null;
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
