import 'dart:async';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:flutter/services.dart';
import 'package:shopping/shared/failures/document_already_exists_failure.dart';

import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/key_not_found.dart';
import 'package:shopping/shared/failures/permission_failures.dart';
import 'package:shopping/shared/failures/sqflite_exceptions.dart';
import 'package:shopping/shared/failures/sqflite_failures.dart';
import 'package:shopping/shared/failures/timeout_failure.dart';
import 'package:shopping/shared/failures/unknown_failure.dart';

import 'dio_failures.dart';
import 'firebase_failures.dart';
import 'formate_and_file_system_failures.dart';
import 'platform_failure.dart';

class FailureMapper {
  static RequestOptions _ro() => RequestOptions(path: '');

  // =========================================================
  // =============== Exception -> Failure ====================
  // =========================================================

  static Failure fromException(Exception e) {
    // Sqflite
    if (e is DatabaseException) {
      return DatabaseFailure(e.message);
    }

    // File system
    if (e is FileSystemException) {
      return FileSystemFailure(e.message);
    }

    // Format
    if (e is FormatException) {
      return FormatFailure(e.message);
    }

    // Platform
    if (e is PlatformException) {
      return PlatformFailure(e.message ?? '', code: e.code);
    }

    if (e is MissingPluginException) {
      return MissingPluginFailure(e.message ?? '');
    }

    // Timeout
    if (e is TimeoutException) {
      return TimeoutFailure(e.message ?? 'Weak Internet');
    }

    // Key not found
    if (e is KeyNotFoundException) {
      return KeyNotFoundFailure(e.message);
    }

    // Dio
    if (e is DioException) {
      switch (e.type) {
        case DioExceptionType.connectionError:
          if (e.response?.statusCode == 403 || e.response?.statusCode == 429) {
            return DioFailure(
              "Service temporarily blocked",
              statusCode: e.response?.statusCode,
            );
          }

          return DioFailure("No Internet Connection");

        case DioExceptionType.cancel:
          return CancelTokenFailure("cancel token is canceled");

        case DioExceptionType.sendTimeout:
        case DioExceptionType.receiveTimeout:
          return DioFailure("Connection Timeout");

        case DioExceptionType.badCertificate:
          return DioFailure(
            "Invalid SSL Certificate",
          );

        case DioExceptionType.badResponse:
          final response = e.response;
          final status = response?.statusCode;
          final data = response?.data;

          if (data is String && data.contains("<html")) {
            return DioFailure(
              "Service blocked by provider",
              statusCode: status,
            );
          }

          if (status == 401) {
            return UnauthorizedFailure(
              "Unauthorized",
            );
          }

          if (status == 404) {
            return DocumentNotFoundFailure("Not Found");
          }


          // Firebase REST
          if (data is Map &&
              data["error"] is Map &&
              data["error"]["message"] is String) {
            final code = data["error"]["message"];
            if (data["error"]["status"] == "ALREADY_EXISTS") {
              return DocumentAlreadyExistsFailure("ALREADY_EXISTS");
            }
            if(code == "USER_DISABLED" || code == "INVALID_REFRESH_TOKEN"){
              return UnauthorizedFailure(code);
            }
            return FirebaseFailure(
              _firebaseMessage(code),
              firebaseCode: code,
            );
          }

          if (status != null) {
            print("STATUS: ${e.response?.statusCode}");
            print("DATA: ${e.response?.data}");
            print("MESSAGE: ${e.message}");
            return DioFailure(
              "HTTP Error",
              statusCode: status,
            );
          }

          return DioFailure("Invalid Server Response");

        default:
          return DioFailure("Unexpected Server Error");
      }
    }

    // Firebase native
    if (e is FirebaseException) {
      return FirebaseFailure(
        e.message,
        firebaseCode: e.firebaseCode,
      );
    }

    // Permissions
    if (e is CameraPermissionException) {
      return CameraPermissionFailure(e.message);
    }

    if (e is GalleryPermissionException) {
      return GalleryPermissionFailure(e.message);
    }

    if (e is LocationPermissionException) {
      return LocationPermissionFailure(e.message);
    }

    return UnknownFailure('Unexpected error occurred');
  }

  // =========================================================
  // =============== Failure -> Exception ====================
  // =========================================================

  static Exception toException(Failure failure) {
    // Sqflite
    if (failure is DatabaseFailure) {
      return DatabaseException(failure.message);
    }

    // File system
    if (failure is FileSystemFailure) {
      return FileSystemException(failure.message);
    }

    // Format
    if (failure is FormatFailure) {
      return FormatException(failure.message);
    }

    // Platform
    if (failure is PlatformFailure) {
      return PlatformException(
        message: failure.message,
        code: failure.code,
      );
    }

    if (failure is MissingPluginFailure) {
      return MissingPluginException(failure.message);
    }

    // Timeout
    if (failure is TimeoutFailure) {
      return TimeoutException(failure.message);
    }

    // Key not found
    if (failure is KeyNotFoundFailure) {
      return KeyNotFoundException(failure.message);
    }

    // Cancel
    if (failure is CancelTokenFailure) {
      return DioException(
        type: DioExceptionType.cancel,
        message: failure.message,
        requestOptions: _ro(),
      );
    }

    // Document not found
    if (failure is DocumentNotFoundFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 404,
          statusMessage: 'NOT_FOUND',
        ),
      );
    }

    // Firebase
    if (failure is FirebaseFailure) {
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 400,
          data: {
            "error": {
              "message": failure.firebaseCode,
            }
          },
        ),
      );
    }

    if(failure is DocumentAlreadyExistsFailure){
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 409,
          data: {
            "error": {
              "message": failure.message,
              "code": 409,
              "status": "ALREADY_EXISTS"
            }
          },
        ),
      );
    }

    if(failure is UnauthorizedFailure){
      return DioException(
        type: DioExceptionType.badResponse,
        message: failure.message,
        requestOptions: _ro(),
        response: Response(
          requestOptions: _ro(),
          statusCode: 401,
          statusMessage: 'Unauthorized',
        ),
      );
    }

    // Dio
    if (failure is DioFailure) {
      if (failure.statusCode != null) {
        return DioException(
          type: DioExceptionType.badResponse,
          message: failure.message,
          requestOptions: _ro(),
          response: Response(
            requestOptions: _ro(),
            statusCode: failure.statusCode,
          ),
        );
      }

      if (failure.message == "No Internet Connection") {
        return DioException(
          type: DioExceptionType.connectionError,
          message: failure.message,
          requestOptions: _ro(),
        );
      }

      if (failure.message == "Connection Timeout") {
        return DioException(
          type: DioExceptionType.receiveTimeout,
          message: failure.message,
          requestOptions: _ro(),
        );
      }

      if (failure.message == "Invalid SSL Certificate") {
        return DioException(
          type: DioExceptionType.badCertificate,
          message: failure.message,
          requestOptions: _ro(),
        );
      }



      return DioException(
        type: DioExceptionType.unknown,
        message: failure.message,
        requestOptions: _ro(),
      );
    }

    // Permissions
    if (failure is CameraPermissionFailure) {
      return CameraPermissionException(failure.message);
    }

    if (failure is GalleryPermissionFailure) {
      return GalleryPermissionException(failure.message);
    }

    if (failure is LocationPermissionFailure) {
      return LocationPermissionException(failure.message);
    }

    return Exception('Unexpected error occurred');
  }

  // =========================================================
  // ================= Helpers ===============================
  // =========================================================

  static String _firebaseMessage(String code) {
    if (code.contains("Document already exists")) {
      return "";
    }


    switch (code) {
      case "EMAIL_EXISTS":
        return "Email already exists";
      case "OPERATION_NOT_ALLOWED":
        return "Operation not allowed";
      case "TOO_MANY_ATTEMPTS_TRY_LATER":
        return "Too many attempts. Try again later";
      case "EMAIL_NOT_FOUND":
        return "Email not found";
      case "INVALID_PASSWORD":
        return "Incorrect password";
      case "USER_DISABLED":
        return "User account disabled";
      case "INVALID_ID_TOKEN":
      case "TOKEN_EXPIRED":
        return "Session expired. Please login again";
      case "INVALID_LOGIN_CREDENTIALS":
        return "invalid username or password";
      default:
        return "Firebase Error";
    }
  }
}