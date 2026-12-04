import 'dart:async';
import 'dart:collection';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';

import '../../failures/bad_response/auth_failures/auth_failures.dart';

class ExpiredTokenInterceptor extends Interceptor {
  final Dio dio;
  final FutureOr<void> Function() onSessionExpired;
  final FutureOr<void> Function() clearSessionFunction;
  final Future<Either<Failure, String>> Function({
    required CancelToken cancelToken,
  })
  refreshSessionFunction;
  CancelToken? refreshCancelToken;

  ExpiredTokenInterceptor({
    required this.dio,
    required this.onSessionExpired,
    required this.clearSessionFunction,
    required this.refreshSessionFunction,
  });

  Future<void>? refreshTask;
  final Queue<PendingRequest> pendingRequests = Queue<PendingRequest>();

  static const String retryKey = '__token_retry__';
  static const String isRefreshCallKey =
      DioHelper.refreshSessionRequestExtraKey;

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final int? status = err.response?.statusCode;

    // Not 401 -> normal flow
    if (status != 401) return handler.next(err);

    // Don't intercept refresh call itself (avoid infinite loop)
    if (isRefreshCall(err.requestOptions)) return handler.next(err);

    // Only Firebase user-token requests can be refreshed with this token.
    if (err.requestOptions.extra[DioHelper.userAccessTokenExtraKey] != true) {
      return handler.next(err);
    }

    // Already retried once -> don't loop forever
    if (err.requestOptions.extra[retryKey] == true) return handler.next(err);

    final PendingRequest pending = PendingRequest(
      requestOptions: err.requestOptions,
      originalError: err,
    );

    pendingRequests.add(pending);

    // Start refresh once; others await same task
    refreshTask ??= refreshAndReplay();

    try {
      final Response<dynamic> response = await pending.completer.future;
      return handler.resolve(response);
    } on DioException catch (e) {
      return handler.reject(e);
    } catch (e) {
      return handler.reject(
        DioException(
          requestOptions: pending.requestOptions,
          error: e,
          type: DioExceptionType.unknown,
        ),
      );
    }
  }

  bool isRefreshCall(RequestOptions o) {
    // Preferred: mark refresh request with extra[isRefreshCallKey] = true
    if (o.extra[isRefreshCallKey] == true) return true;

    // Fallback: customize per your API
    final String requestPath = o.path.toLowerCase();
    return requestPath.contains('refresh');
  }

  Future<void> refreshAndReplay() async {
    refreshCancelToken?.cancel();
    refreshCancelToken = CancelToken();
    try {
      final Either<Failure, String> result = await refreshSessionFunction(
        cancelToken: refreshCancelToken!,
      );

      try {
        if (result.isLeft()) {
          final Failure failure = result.swap().getOrElse(
            () => throw StateError('Expected a session-refresh failure'),
          );
          if (isTerminalRefreshFailure(failure)) {
            await expireSession(failure);
          } else {
            rejectAllWithFailure(failure);
          }
          return;
        }

        final String accessToken = result.getOrElse(
          () => throw StateError('Expected a refreshed access token'),
        );
        while (pendingRequests.isNotEmpty) {
          final PendingRequest pending = pendingRequests.removeFirst();

          if (pending.requestOptions.cancelToken?.isCancelled == true) {
            pending.completer.completeError(
              DioException(
                requestOptions: pending.requestOptions,
                type: DioExceptionType.cancel,
                error: 'cancelled',
              ),
            );
            continue;
          }

          try {
            final Response response = await retryWithNewToken(
              pending.requestOptions,
              accessToken,
            );
            pending.completer.complete(response);
          } on DioException catch (error, stackTrace) {
            final Failure failure = FailureMapper.fromObject(error, stackTrace);
            pending.completer.completeError(
              asDioFailure(failure, pending.requestOptions, error.response),
            );
          } on Exception catch (error, stackTrace) {
            final Failure failure = FailureMapper.fromObject(error, stackTrace);
            pending.completer.completeError(
              asDioFailure(failure, pending.requestOptions, null),
            );
          }
        }
      } catch (e, st) {
        // unexpected error during refresh pipeline
        final Failure failure = FailureMapper.fromObject(e, st);
        rejectAllWithFailure(failure);
      }
    } finally {
      refreshCancelToken?.cancel();
      refreshCancelToken = null;
      refreshTask = null;
    }
  }

  bool isTerminalRefreshFailure(Failure failure) {
    return failure is InvalidCredentialFailure ||
        failure is RefreshTokenInvalidFailure ||
        failure is TokenExpiredFailure ||
        failure is SessionExpiredFailure ||
        failure is UnauthenticatedFailure ||
        failure is UserDisabledFailure ||
        failure is UserNotFoundFailure;
  }

  Future<void> expireSession(Failure failure) async {
    try {
      await clearSessionFunction();
    } catch (_) {
      // Reject pending requests even if local session cleanup fails.
    }
    try {
      await onSessionExpired();
    } catch (_) {
      // Reject the requests even if the UI notification callback fails.
    }

    rejectAllWithFailure(failure);
  }

  void rejectAllWithFailure(Failure failure) {
    while (pendingRequests.isNotEmpty) {
      final PendingRequest pending = pendingRequests.removeFirst();
      pending.completer.completeError(
        asDioFailure(
          failure,
          pending.requestOptions,
          pending.originalError.response,
        ),
      );
    }
  }

  DioException asDioFailure(
    Failure failure,
    RequestOptions requestOptions,
    Response? response,
  ) {
    return DioException(
      requestOptions: requestOptions,
      response: response,
      type: DioExceptionType.unknown,
      error: failure, // <== callers will receive Failure via mapper
    );
  }

  Future<Response<dynamic>> retryWithNewToken(
    RequestOptions requestOptions,
    String accessToken,
  ) async {
    final Map<String, dynamic> headers = Map<String, dynamic>.from(
      requestOptions.headers,
    );
    headers['Authorization'] = 'Bearer $accessToken';

    final Map<String, dynamic> extra = Map<String, dynamic>.from(
      requestOptions.extra,
    );
    extra[retryKey] = true;

    final dynamic data = cloneRequestData(requestOptions.data);
    final Uri retryUri = requestOptions.uri.replace(
      query: null,
      fragment: null,
    );

    return dio.request<dynamic>(
      retryUri.toString(),
      data: data,
      queryParameters: requestOptions.queryParameters,
      options: Options(
        method: requestOptions.method,
        headers: headers,
        responseType: requestOptions.responseType,
        contentType: requestOptions.contentType,
        followRedirects: requestOptions.followRedirects,
        validateStatus: requestOptions.validateStatus,
        receiveDataWhenStatusError: requestOptions.receiveDataWhenStatusError,
        sendTimeout: requestOptions.sendTimeout,
        receiveTimeout: requestOptions.receiveTimeout,
        extra: extra,
      ),
      cancelToken: requestOptions.cancelToken,
      onSendProgress: requestOptions.onSendProgress,
      onReceiveProgress: requestOptions.onReceiveProgress,
    );
  }

  dynamic cloneRequestData(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
  }
}

class PendingRequest {
  PendingRequest({required this.requestOptions, required this.originalError});

  final RequestOptions requestOptions;
  final DioException originalError;
  final Completer<Response> completer = Completer<Response>();
}
