import 'dart:async';
import 'dart:collection';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

import '../../../../shared/app_constants.dart';
import '../../../../shared/failures/dio_failures.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';
import '../local/secure_storage_helper.dart';
import '../../../../shared/components/toast.dart';

class ExpiredTokenInterceptor extends Interceptor {
  final Dio dio;
  final Function() logoutFunction;
  ExpiredTokenInterceptor(this.dio, this.logoutFunction);

  Future<void>? _refreshTask;
  final Queue<_PendingRequest> _pending = Queue<_PendingRequest>();

  static const String _kRetryKey = '__token_retry__';
  static const String _kIsRefreshCallKey = '__is_refresh_call__';

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) async {
    final status = err.response?.statusCode;

    // Not 401 -> normal flow
    if (status != 401) return handler.next(err);

    // Don't intercept refresh call itself (avoid infinite loop)
    if (_isRefreshCall(err.requestOptions)) return handler.next(err);

    // Already retried once -> don't loop forever
    if (err.requestOptions.extra[_kRetryKey] == true) return handler.next(err);

    final pending = _PendingRequest(
      requestOptions: err.requestOptions,
      originalError: err,
    );

    _pending.add(pending);

    // Start refresh once; others await same task
    _refreshTask ??= _refreshAndReplay();

    try {
      final res = await pending.completer.future;
      return handler.resolve(res);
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

  bool _isRefreshCall(RequestOptions o) {
    // Preferred: mark refresh request with extra[_kIsRefreshCallKey] = true
    if (o.extra[_kIsRefreshCallKey] == true) return true;

    // Fallback: customize per your API
    final p = o.path.toLowerCase();
    return p.contains('refresh');
  }

  Future<void> _refreshAndReplay() async {
    try {
      final Map<String, dynamic> data = {
        "grant_type": "refresh_token",
        "refresh_token": AppConstants.refreshToken!,
      };

      final Either<Failure, Response> result = await DioHelper(dio: dio).post(
        url: "https://securetoken.googleapis.com/v1/token",
        data: data,
        queryParameters: {"key": SecureApiKeys.wepApiKey},
        accessToken: NoAccessToken(),
        options: Options(
          headers: {"Content-Type": Headers.formUrlEncodedContentType},
        ),
        cancelToken: CancelToken(),
      );

      await result.fold(
        (failure) async {
          // Unauthorized => logout immediately
          if (failure is UnauthorizedFailure) {
            showToast(text: 'Unauthorized', state: ToastStates.error);
            final SecureStorageHelper secureStorageHelper = SecureStorageHelper(
              flutterSecureStorage: FlutterSecureStorage(),
            );
            await secureStorageHelper.removeData(
              key: secureStorageHelper.refreshTokenEndPoint,
            );
            logoutFunction();
          } else {
            _rejectAllWithFailure(failure);
          }
        },
        (token) async {
          RefreshTokenResultModel refreshTokenResultModel =
              RefreshTokenResultModel.fromJson(token.data);
          AppConstants.accessToken = refreshTokenResultModel.accessToken;

          while (_pending.isNotEmpty) {
            final p = _pending.removeFirst();

            // If original request got cancelled, don't retry
            if (p.requestOptions.cancelToken?.isCancelled == true) {
              p.completer.completeError(
                DioException(
                  requestOptions: p.requestOptions,
                  type: DioExceptionType.cancel,
                  error: 'cancelled',
                ),
              );
              continue;
            }

            try {
              final response = await _retryWithNewToken(
                p.requestOptions,
                refreshTokenResultModel.accessToken,
              );
              p.completer.complete(response);
            } on DioException catch (e, st) {
              final f = FailureMapper.fromObject(e, st);
              p.completer.completeError(
                _asDioFailure(f, p.requestOptions, e.response),
              );
            } on Exception catch (e, st) {
              final f = FailureMapper.fromObject(e, st);
              p.completer.completeError(
                _asDioFailure(f, p.requestOptions, null),
              );
            }
          }
        },
      );
    } on Exception catch (e, st) {
      // unexpected error during refresh pipeline
      final failure = FailureMapper.fromObject(e, st);
      _rejectAllWithFailure(failure);
    } finally {
      _refreshTask = null;
    }
  }

  void _rejectAllWithFailure(Failure failure) {
    while (_pending.isNotEmpty) {
      final p = _pending.removeFirst();
      p.completer.completeError(
        _asDioFailure(failure, p.requestOptions, p.originalError.response),
      );
    }
  }

  DioException _asDioFailure(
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

  Future<Response<dynamic>> _retryWithNewToken(
    RequestOptions requestOptions,
    String accessToken,
  ) async {
    final headers = Map<String, dynamic>.from(requestOptions.headers);
    headers['Authorization'] = 'Bearer $accessToken';

    final extra = Map<String, dynamic>.from(requestOptions.extra);
    extra[_kRetryKey] = true;

    final data = _cloneRequestData(requestOptions.data);

    return dio.request<dynamic>(
      requestOptions.path,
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

  dynamic _cloneRequestData(dynamic data) {
    if (data is Map) return Map<String, dynamic>.from(data);
  }
}

class _PendingRequest {
  _PendingRequest({required this.requestOptions, required this.originalError});

  final RequestOptions requestOptions;
  final DioException originalError;
  final Completer<Response> completer = Completer<Response>();
}
