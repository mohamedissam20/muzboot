import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/error/app_error.dart';

/// A robust wrapper around [Dio] that centralizes error handling,
/// token injection, and response mapping across the entire application.

abstract class AccessTokenType {}

class UserAccessToken extends AccessTokenType {}

class SpecialAccessToken extends AccessTokenType {
  final String token;

  SpecialAccessToken(this.token);
}

class NoAccessToken extends AccessTokenType {}

class DioHelper {
  final Dio dio;

  const DioHelper({required this.dio});

  Options? _mergeOptions(Options? options, AccessTokenType accessToken) {
    final String? bearerToken = accessToken is UserAccessToken
        ? AppConstants.accessToken
        : accessToken is SpecialAccessToken
        ? accessToken.token
        : null;

    final Map<String, dynamic> newHeaders = Map<String, dynamic>.from(options?.headers ?? {});

    if (bearerToken != null) {
      newHeaders["Authorization"] = 'Bearer $bearerToken';
    }

    return (options ?? Options()).copyWith(headers: newHeaders);
  }

  /// Result-based GET request for migrated features.
  Future<Either<AppError, Response<T>>> getAppError<T>({required String url, Map<String, dynamic>? queryParameters, required AccessTokenType accessToken, Options? options, CancelToken? cancelToken}) {
    return _requestAppError<T>(() => dio.get<T>(url, queryParameters: queryParameters, options: _mergeOptions(options, accessToken), cancelToken: cancelToken));
  }

  /// Result-based POST request for migrated features.
  Future<Either<AppError, Response<T>>> postAppError<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required AccessTokenType accessToken, Options? options, CancelToken? cancelToken}) {
    return _requestAppError<T>(() => dio.post<T>(url, data: data, queryParameters: queryParameters, options: _mergeOptions(options, accessToken), cancelToken: cancelToken));
  }

  /// Result-based PUT request for migrated features.
  Future<Either<AppError, Response<T>>> putAppError<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required AccessTokenType accessToken, Options? options, CancelToken? cancelToken}) {
    return _requestAppError<T>(() => dio.put<T>(url, data: data, queryParameters: queryParameters, options: _mergeOptions(options, accessToken), cancelToken: cancelToken));
  }

  /// Result-based PATCH request for migrated features.
  Future<Either<AppError, Response<T>>> patchAppError<T>({required String url, dynamic data, Map<String, dynamic>? queryParameters, required AccessTokenType accessToken, Options? options, CancelToken? cancelToken}) {
    return _requestAppError<T>(() => dio.patch<T>(url, data: data, queryParameters: queryParameters, options: _mergeOptions(options, accessToken), cancelToken: cancelToken));
  }

  /// Result-based DELETE request for migrated features.
  Future<Either<AppError, Response<T>>> deleteAppError<T>({required String url, required AccessTokenType accessToken, Options? options, CancelToken? cancelToken}) {
    return _requestAppError<T>(() => dio.delete<T>(url, options: _mergeOptions(options, accessToken), cancelToken: cancelToken));
  }

  Future<Either<AppError, Response<T>>> _requestAppError<T>(Future<Response<T>> Function() requestCallable) async {
    try {
      final response = await requestCallable();
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
