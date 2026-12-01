import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/core/failures/failure.dart';

/// A robust wrapper around [Dio] that centralizes error handling,
/// token injection, and response mapping across the entire application.

// Failure

abstract class AccessTokenType {}

class UserAccessToken extends AccessTokenType {}

class SpecialAccessToken extends AccessTokenType {
  final String token;

  SpecialAccessToken(this.token);
}

class NoAccessToken extends AccessTokenType {}

class DioHelper {
  static const String userAccessTokenExtraKey = '__user_access_token__';
  static const String refreshSessionRequestExtraKey = '__is_refresh_call__';

  final Dio dio;

  const DioHelper({required this.dio});

  /// Opens a server-sent event request without buffering its response body.
  Future<Either<Failure, Response<ResponseBody>>> stream({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) async {
    try {
      final response = await dio.get<ResponseBody>(
        url,
        queryParameters: queryParameters,
        cancelToken: cancelToken,
        options: _mergeOptions(
          (options ?? Options()).copyWith(
            responseType: ResponseType.stream,
            receiveTimeout: Duration.zero,
          ),
          accessToken,
        ),
      );
      return Right(response);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  Options? _mergeOptions(Options? options, AccessTokenType accessToken) {
    final String? bearerToken = accessToken is UserAccessToken
        ? AppConstants.accessToken
        : accessToken is SpecialAccessToken
        ? accessToken.token
        : null;

    final Map<String, dynamic> newHeaders = Map<String, dynamic>.from(
      options?.headers ?? {},
    );
    final Map<String, dynamic> newExtra = Map<String, dynamic>.from(
      options?.extra ?? {},
    );

    if (bearerToken != null) {
      newHeaders["Authorization"] = 'Bearer $bearerToken';
    }
    if (accessToken is UserAccessToken) {
      newExtra[userAccessTokenExtraKey] = true;
    } else {
      newExtra.remove(userAccessTokenExtraKey);
    }

    return (options ?? Options()).copyWith(
      headers: newHeaders,
      extra: newExtra,
    );
  }

  /// Result-based GET request for migrated features.
  Future<Either<Failure, Response<T>>> get<T>({
    required String url,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      () => dio.get<T>(
        url,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based POST request for migrated features.
  Future<Either<Failure, Response<T>>> post<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      () => dio.post<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PUT request for migrated features.
  Future<Either<Failure, Response<T>>> put<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      () => dio.put<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based PATCH request for migrated features.
  Future<Either<Failure, Response<T>>> patch<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      () => dio.patch<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Result-based DELETE request for migrated features.
  Future<Either<Failure, Response<T>>> delete<T>({
    required String url,
    dynamic data,
    Map<String, dynamic>? queryParameters,
    required AccessTokenType accessToken,
    Options? options,
    CancelToken? cancelToken,
  }) {
    return _request<T>(
      () => dio.delete<T>(
        url,
        data: data,
        queryParameters: queryParameters,
        options: _mergeOptions(options, accessToken),
        cancelToken: cancelToken,
      ),
    );
  }

  /// Fires multiple requests **in parallel** and returns either
  /// the first [Failure] encountered or a list of all [Response]s
  /// in the same order as [requests].
  ///
  /// Example:
  /// ```dart
  /// final result = await dioHelper.parallel([
  ///   dioHelper.get(url: '...', accessToken: UserAccessToken()),
  ///   dioHelper.post(url: '...', accessToken: UserAccessToken()),
  /// ]);
  /// ```
  Future<Either<Failure, List<Response<T>>>> parallel<T>(
    List<Future<Either<Failure, Response<T>>>> requests,
  ) async {
    final List<Either<Failure, Response<T>>> results = await Future.wait(
      requests,
    );

    for (final result in results) {
      if (result.isLeft()) {
        return Left(result.swap().getOrElse(() => throw Exception()));
      }
    }

    return Right(
      results.map((r) => r.getOrElse(() => throw Exception())).toList(),
    );
  }

  Future<Either<Failure, Response<T>>> _request<T>(
    Future<Response<T>> Function() requestCallable,
  ) async {
    try {
      final response = await requestCallable();
      return Right(response);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
