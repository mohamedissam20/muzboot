import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';

/// Turns an SSE response into a typed stream using a caller-provided mapper.
///
/// This service owns SSE transport parsing and error conversion. It does not
/// know the event payload format; the caller supplies a mapper for that.
abstract final class SseStreamingMethod {
  static const int _maxRetryDelaySeconds = 30;
  static const Duration _stableConnectionDuration = Duration(seconds: 30);

  static Future<Either<Failure, Stream<Either<Failure, T>>>> listen<T>({
    required Future<Either<Failure, Response<ResponseBody>>> Function() request,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async {
    return Right(
      _listenWithReconnect<T>(
        request: request,
        mapper: mapper,
        cancelToken: cancelToken,
      ),
    );
  }

  static Stream<Either<Failure, T>> _listenWithReconnect<T>({
    required Future<Either<Failure, Response<ResponseBody>>> Function() request,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async* {
    var retryAttempt = 0;

    while (!cancelToken.isCancelled) {
      Either<Failure, Response<ResponseBody>> responseResult;
      try {
        responseResult = await request();
      } catch (error, stackTrace) {
        responseResult = Left(FailureMapper.fromObject(error, stackTrace));
      }

      if (cancelToken.isCancelled) return;

      if (responseResult.isLeft()) {
        yield Left(responseResult.swap().getOrElse(() => throw Exception()));
        if (!await _waitBeforeRetry(retryAttempt, cancelToken)) return;
        retryAttempt = _nextRetryAttempt(retryAttempt);
        continue;
      }

      final response = responseResult.getOrElse(() => throw Exception());
      final body = response.data;
      if (body == null) {
        yield Left(
          FailureMapper.fromObject(
            const FormatException('SSE response body is null.'),
            StackTrace.current,
          ),
        );
        if (!await _waitBeforeRetry(retryAttempt, cancelToken)) return;
        retryAttempt = _nextRetryAttempt(retryAttempt);
        continue;
      }

      final connectedAt = DateTime.now();
      var streamFailed = false;
      await for (final item in _mapResponse<T>(
        body: body,
        mapper: mapper,
        cancelToken: cancelToken,
      )) {
        if (cancelToken.isCancelled) return;

        if (item.isLeft()) {
          yield item;
          streamFailed = true;
          break;
        }

        yield item;
      }

      if (cancelToken.isCancelled) return;

      if (!streamFailed) {
        yield Left(
          FailureMapper.fromObject(
            StateError('The SSE connection closed.'),
            StackTrace.current,
          ),
        );
      }

      if (DateTime.now().difference(connectedAt) >= _stableConnectionDuration) {
        retryAttempt = 0;
      }
      if (!await _waitBeforeRetry(retryAttempt, cancelToken)) return;
      retryAttempt = _nextRetryAttempt(retryAttempt);
    }
  }

  static Stream<Either<Failure, T>> _mapResponse<T>({
    required ResponseBody body,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async* {
    try {
      await for (final value in mapper(SseParser.parse(body.stream))) {
        if (cancelToken.isCancelled) {
          return;
        }

        yield Right(value);
      }
    } catch (error, stackTrace) {
      // Closing a stream through its CancelToken is an expected lifecycle event.
      if (cancelToken.isCancelled) {
        return;
      }

      yield Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static int _nextRetryAttempt(int retryAttempt) {
    return retryAttempt < 5 ? retryAttempt + 1 : 5;
  }

  static Future<bool> _waitBeforeRetry(
    int retryAttempt,
    CancelToken cancelToken,
  ) async {
    if (cancelToken.isCancelled) return false;

    final exponent = retryAttempt < 5 ? retryAttempt : 5;
    final seconds = 1 << exponent;
    final delay = Duration(
      seconds: seconds < _maxRetryDelaySeconds
          ? seconds
          : _maxRetryDelaySeconds,
    );

    await Future.any<void>([
      Future<void>.delayed(delay),
      cancelToken.whenCancel.then<void>((_) {}),
    ]);

    return !cancelToken.isCancelled;
  }
}
