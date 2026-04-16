import 'dart:async';
import 'dart:collection';

import 'package:dio/dio.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../../../shared/app_constants.dart';
import '../../../../shared/failures/dio_failures.dart';
import '../../../../shared/failures/failure_abstract_class.dart';
import '../../../../shared/failures/failure_mapper.dart';
import '../../../../shared/methods/authentication_methods/refresh_token/network/refresh_token_helper.dart';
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
      final RefreshTokenHelper refreshTokenHelper = RefreshTokenHelper(
        dio: dio,
      );

      final result = await refreshTokenHelper.refreshToken(
        refreshToken: AppConstants.refreshToken!,
        cancelToken: CancelToken(),
        // IMPORTANT (recommended inside helper):
        // options: Options(extra: {_kIsRefreshCallKey: true})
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
          AppConstants.accessToken = token.accessToken;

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
                token.accessToken,
              );
              p.completer.complete(response);
            } on DioException catch (e) {
              final f = FailureMapper.fromException(e);
              p.completer.completeError(
                _asDioFailure(f, p.requestOptions, e.response),
              );
            } on Exception catch (e) {
              final f = FailureMapper.fromException(e);
              p.completer.completeError(
                _asDioFailure(f, p.requestOptions, null),
              );
            }
          }
        },
      );
    } on Exception catch (e) {
      // unexpected error during refresh pipeline
      final failure = FailureMapper.fromException(e);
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

// class ExpiredTokenInspector extends Interceptor {
//   final Dio dio;
//
//   bool _isRefreshing = false;
//   final List<Completer<Response>> _queue = [];
//
//   ExpiredTokenInspector(this.dio);
//
//   @override
//   void onError(DioException err, ErrorInterceptorHandler handler) async {
//     print('🚨 Dio error: ${err.response?.statusCode} '
//         '→ ${err.requestOptions.path}');
//
//     // Ignore non-401 or refresh endpoint itself
//     if (err.response?.statusCode != 401) {
//       return handler.next(err);
//     }
//
//     final completer = Completer<Response>();
//     _queue.add(completer);
//
//     if (!_isRefreshing) {
//       _isRefreshing = true;
//       print('🔄 Access token expired → refreshing...');
//
//       try {
//         final Either<Failure, RefreshTokenResultModel> result =
//         await user_di.sl<RefreshTokenHelper>().refreshToken(
//           refreshToken: AppConstants.refreshToken!,
//           cancelToken: CancelToken(),
//         );
//
//         result.fold(
//               (Failure failure) {
//                 if(failure is UnauthorizedFailure){
//                   showToast(text: 'Unauthorized', state: ToastStates.error);
//                   UserConstants.appCubit.logout();
//                 }
//                 else{
//                   print('❌ Refresh token failed: ${failure.message}');
//                 }
//             for (final c in _queue) {
//               if (!c.isCompleted) {
//                 c.completeError(failure);
//               }
//             }
//
//             _queue.clear();
//             _isRefreshing = false;
//           },
//               (RefreshTokenResultModel token) async {
//             print('✅ Token refreshed successfully');
//
//             AppConstants.accessToken = token.accessToken;
//
//             for (final c in _queue) {
//               try {
//                 final RequestOptions options = err.requestOptions;
//
//                 options.headers['Authorization'] =
//                 'Bearer ${token.accessToken}';
//
//                 final Response response = await dio.fetch(options);
//                 if (!c.isCompleted) {
//                   c.complete(response);
//                 }
//               } on Exception catch (e) {
//                 print('❌ Retry request failed: $e');
//                 if (!c.isCompleted) {
//                   c.completeError(FailureMapper.fromException(e));
//                 }
//               }
//             }
//
//             _queue.clear();
//             _isRefreshing = false;
//           },
//         );
//       } on Exception catch (e) {
//         print('💥 Unexpected refresh error: $e');
//
//         for (final c in _queue) {
//           if (!c.isCompleted) {
//             c.completeError(FailureMapper.fromException(e));
//           }
//         }
//
//         _queue.clear();
//         _isRefreshing = false;
//       }
//     }
//
//     try {
//       final Response response = await completer.future;
//       print('🔁 Request retried successfully');
//       return handler.resolve(response);
//     } catch (e) {
//       print('🚫 Request retry failed → forwarding error');
//       return handler.next(err);
//     }
//   }
// }
