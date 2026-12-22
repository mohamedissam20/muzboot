import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shopping/user/core/entities_and_models/session_entity.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/features/logout/domain/entities/logout_result_entity.dart';
import 'package:shopping/user/core/features/logout/domain/use_cases/logout_use_case.dart';
import 'package:shopping/user/core/features/refresh_token/domain/failures/refresh_token_failure_mapper.dart';
import 'package:shopping/user/core/features/refresh_token/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/router/routes.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_helper.dart';
import 'package:shopping/user/core/services/remote/dio/dio_request_types.dart';
import 'package:shopping/user/core/services/remote/server_end_points.dart';
import 'package:shopping/user/core/utils/dialog.dart';

class TokenManagerInterceptor extends Interceptor {
  final Dio dio;
  final SecureStorageHelper secureStorageHelper;
  final RefreshCurrentSessionUseCase refreshCurrentSessionUseCase;
  final LogoutUseCase logoutUseCase;

  Future<Either<Failure, Unit>>? refreshTask;
  CancelToken? refreshCancelToken;
  Future<Either<Failure, LogoutResultEntity>>? logoutTask;
  CancelToken? logoutCancelToken;
  Future<Either<Failure, LogoutResultEntity>?>? sessionExpiredDialogTask;

  TokenManagerInterceptor({required this.dio, required this.secureStorageHelper, required this.refreshCurrentSessionUseCase, required this.logoutUseCase});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final Object? jwtExtra = options.extra[DioHelper.jwtExtraKey];
    final JwtType jwt = jwtExtra is JwtType ? jwtExtra : JwtType.non;

    if (jwt == JwtType.special) {
      final Object? tokenExtra = options.extra[DioHelper.tokenExtraKey];
      if (tokenExtra is! String || tokenExtra.trim().isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'A special JWT was selected, but no token was provided.', code: 'JWT_TOKEN_REQUIRED'), handler);
        return;
      }
      setHeader(options.headers, 'Authorization', 'Bearer ${tokenExtra.trim()}');
    }

    if (jwt == JwtType.stored) {
      final Either<Failure, String> accessTokenResult = await secureStorageHelper.getData(key: secureStorageHelper.accessTokenEndPoint);
      if (accessTokenResult.isLeft()) {
        rejectWithFailure(options, accessTokenResult.swap().getOrElse(() => throw StateError('Expected an access-token failure')), handler);
        return;
      }

      final String accessToken = accessTokenResult.getOrElse(() => throw StateError('Expected a stored access token'));
      if (accessToken.trim().isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'The stored access token is empty.', code: 'JWT_ACCESS_TOKEN_EMPTY'), handler);
        return;
      }
      setHeader(options.headers, 'Authorization', 'Bearer ${accessToken.trim()}');
    }

    final Object? apiKeyExtra = options.extra[DioHelper.apiKeyExtraKey];
    if (apiKeyExtra != null && apiKeyExtra is! ApiKeyType) {
      rejectWithFailure(options, const UnknownFailure(message: 'The API key mode in request extras is invalid.', code: 'API_KEY_TYPE_INVALID'), handler);
      return;
    }

    if (apiKeyExtra == ApiKeyType.stored) {
      final String storedApiKey = ServerEndPoints.storedApiKey.trim();
      if (storedApiKey.isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'A stored API key was requested, but API_KEY is not configured.', code: 'API_KEY_NOT_CONFIGURED'), handler);
        return;
      }
      setHeader(options.headers, 'apikey', storedApiKey);
    }

    if (apiKeyExtra == ApiKeyType.special) {
      final Object? apiKeyMapExtra = options.extra[DioHelper.apiKeyMapExtraKey];
      if (apiKeyMapExtra is! Map) {
        rejectWithFailure(options, const UnknownFailure(message: 'A special API key was selected, but its header map was not provided.', code: 'API_KEY_MAP_REQUIRED'), handler);
        return;
      }

      final Map<Object?, Object?> apiKeyMap = Map<Object?, Object?>.from(apiKeyMapExtra);
      if (apiKeyMap.isEmpty) {
        rejectWithFailure(options, const UnknownFailure(message: 'The special API key header map is empty.', code: 'API_KEY_MAP_EMPTY'), handler);
        return;
      }

      for (final MapEntry<Object?, Object?> entry in apiKeyMap.entries) {
        if (entry.key is! String || entry.value is! String || (entry.key as String).trim().isEmpty || (entry.value as String).trim().isEmpty) {
          rejectWithFailure(options, const UnknownFailure(message: 'Every special API key entry needs a non-empty header name and value.', code: 'API_KEY_MAP_INVALID'), handler);
          return;
        }
        setHeader(options.headers, (entry.key as String).trim(), (entry.value as String).trim());
      }
    }

    handler.next(options);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    if (err.response?.statusCode != 401 || err.requestOptions.extra[DioHelper.jwtExtraKey] != JwtType.stored || err.requestOptions.extra[DioHelper.refreshSessionRequestExtraKey] == true || err.requestOptions.extra[DioHelper.retryExtraKey] == true || !isReplayable(err.requestOptions)) {
      handler.next(err);
      return;
    }

    final Either<Failure, Unit> refreshResult = await refreshAccessToken();
    if (refreshResult.isLeft()) {
      Failure failureToReject = refreshResult.swap().getOrElse(() => throw StateError('Expected an access-token refresh failure'));
      if (isTerminalRefreshFailure(failureToReject)) {
        final Either<Failure, LogoutResultEntity>? logoutResult = await showSessionExpiredDialog(failureToReject);
        if (logoutResult != null && logoutResult.isLeft()) {
          final Failure logoutFailure = logoutResult.swap().getOrElse(() => throw StateError('Expected an expired-session logout failure'));
          failureToReject = CacheWriteFailure(message: 'The session expired, and its local data could not be fully cleared.', rawError: <String, Object?>{'refreshFailure': failureToReject, 'logoutFailure': logoutFailure}, stackTrace: failureToReject.stackTrace ?? StackTrace.current);
        }
      }
      handler.reject(DioException(requestOptions: err.requestOptions, response: err.response, error: failureToReject, type: DioExceptionType.unknown));
      return;
    }

    err.requestOptions.extra[DioHelper.retryExtraKey] = true;
    try {
      final Response<dynamic> response = await dio.fetch<dynamic>(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (retryError) {
      handler.reject(retryError);
    }
  }

  Future<Either<Failure, Unit>> refreshAccessToken() {
    if (refreshTask == null) {
      refreshCancelToken = CancelToken();
      final Future<Either<Failure, SessionEntity>> refreshResult = refreshCurrentSessionUseCase.call(cancelToken: refreshCancelToken!);
      refreshTask = refreshResult
          .then<Either<Failure, Unit>>((Either<Failure, SessionEntity> result) {
            if (result.isLeft()) {
              return Left(result.swap().getOrElse(() => throw StateError('Expected a current-session refresh failure')));
            }

            return const Right(unit);
          })
          .whenComplete(() {
            refreshCancelToken?.cancel();
            refreshCancelToken = null;
            refreshTask = null;
          });
    }
    return refreshTask!;
  }

  Future<Either<Failure, LogoutResultEntity>?> showSessionExpiredDialog(Failure failure) {
    if (sessionExpiredDialogTask != null) return sessionExpiredDialogTask!;

    final Future<Either<Failure, LogoutResultEntity>?> dialogTask = showSessionExpiredDialogAndLogout(failure);
    sessionExpiredDialogTask = dialogTask;
    dialogTask.then<void>(
      (Either<Failure, LogoutResultEntity>? result) {
        if (identical(sessionExpiredDialogTask, dialogTask)) {
          sessionExpiredDialogTask = null;
        }
      },
      onError: (Object error, StackTrace stackTrace) {
        if (identical(sessionExpiredDialogTask, dialogTask)) {
          sessionExpiredDialogTask = null;
        }
      },
    );
    return dialogTask;
  }

  Future<Either<Failure, LogoutResultEntity>?> showSessionExpiredDialogAndLogout(Failure failure) async {
    final BuildContext? navContext = Routes.rootNavigatorKey.currentContext;
    if (navContext == null) return null;

    final Completer<Either<Failure, LogoutResultEntity>> logoutCompleter = Completer<Either<Failure, LogoutResultEntity>>();
    bool didConfirmLogout = false;
    await showAppJustOkDialog(
      context: navContext,
      title: 'Session expired',
      content: failure.message,
      type: DialogType.error,
      onOk: () async {
        didConfirmLogout = true;
        try {
          final Either<Failure, LogoutResultEntity> logoutResult = await logoutExpiredSession();
          if (!logoutCompleter.isCompleted) {
            logoutCompleter.complete(logoutResult);
          }
        } on Object catch (error, stackTrace) {
          if (!logoutCompleter.isCompleted) {
            logoutCompleter.complete(Left(FailureMapper.fromObject(error, stackTrace)));
          }
        }
      },
    );

    if (!didConfirmLogout) return null;
    return logoutCompleter.future;
  }

  Future<Either<Failure, LogoutResultEntity>> logoutExpiredSession() {
    if (logoutTask == null) {
      logoutCancelToken = CancelToken();
      logoutTask = logoutUseCase.call(cancelToken: logoutCancelToken!, revokeRemoteSession: false).whenComplete(() {
        logoutCancelToken?.cancel();
        logoutCancelToken = null;
        logoutTask = null;
      });
    }
    return logoutTask!;
  }

  bool isReplayable(RequestOptions options) {
    final dynamic data = options.data;
    return data is! FormData && data is! Stream && data is! MultipartFile;
  }

  bool isTerminalRefreshFailure(Failure failure) {
    return RefreshTokenFailureMapper.isStoredTokenUnavailableFailure(failure);
  }

  void setHeader(Map<String, dynamic> headers, String name, String value) {
    final List<String> existingNames = headers.keys.toList();
    for (final String existingName in existingNames) {
      if (existingName.toLowerCase() == name.toLowerCase()) {
        headers.remove(existingName);
      }
    }
    headers[name] = value;
  }

  void rejectWithFailure(RequestOptions options, Failure failure, RequestInterceptorHandler handler) {
    handler.reject(DioException(requestOptions: options, error: failure, type: DioExceptionType.unknown));
  }
}
