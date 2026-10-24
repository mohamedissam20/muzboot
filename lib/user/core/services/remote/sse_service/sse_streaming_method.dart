import 'dart:async';
import 'dart:math';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/remote/sse_service/sse_parser.dart';

/// Converts an SSE response into a stream and owns its reconnect lifecycle.
abstract final class SseStreamingMethod {
  static const int _maxRetryDelaySeconds = 30;
  static const Duration _stableConnectionDuration = Duration(seconds: 30);
  static final Random _random = Random();
  static final Connectivity _connectivity = Connectivity();

  static Future<Either<Failure, Stream<Either<Failure, T>>>> listen<T>({
    required Future<Either<Failure, Response<ResponseBody>>> Function(
      CancelToken attemptToken,
    )
    request,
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
    required Future<Either<Failure, Response<ResponseBody>>> Function(
      CancelToken attemptToken,
    )
    request,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async* {
    var retryAttempt = 0;
    CancelToken? activeAttemptToken;
    Completer<bool>? activeRetryCompleter;
    cancelToken.whenCancel.then<void>((reason) {
      final attemptToken = activeAttemptToken;
      if (attemptToken != null && !attemptToken.isCancelled) {
        attemptToken.cancel(reason);
      }
      final retryCompleter = activeRetryCompleter;
      if (retryCompleter != null && !retryCompleter.isCompleted) {
        retryCompleter.complete(false);
      }
    });

    while (!cancelToken.isCancelled) {
      final attemptToken = CancelToken();
      activeAttemptToken = attemptToken;
      var connectivityInterrupted = false;
      var networkAvailable = false;
      bool? previousNetworkAvailability;
      try {
        previousNetworkAvailability = _hasNetwork(
          await _connectivity.checkConnectivity(),
        );
      } catch (_) {
        // Retry backoff remains available if the platform check is unavailable.
      }
      final connectivitySubscription = _connectivity.onConnectivityChanged
          .listen((results) {
            final currentNetworkAvailability = _hasNetwork(results);
            final connectivityChanged =
                previousNetworkAvailability != null &&
                previousNetworkAvailability != currentNetworkAvailability;
            previousNetworkAvailability = currentNetworkAvailability;
            if (!connectivityChanged) return;

            connectivityInterrupted = true;
            networkAvailable = currentNetworkAvailability;
            // Abort a stale socket on both loss and return of connectivity.
            if (!attemptToken.isCancelled) {
              attemptToken.cancel('Connectivity changed');
            }
          });

      try {
        Either<Failure, Response<ResponseBody>> responseResult;
        try {
          responseResult = await request(attemptToken);
        } catch (error, stackTrace) {
          responseResult = Left(FailureMapper.fromObject(error, stackTrace));
        }

        if (cancelToken.isCancelled) return;

        if (connectivityInterrupted && networkAvailable) {
          retryAttempt = 0;
          continue;
        }

        if (responseResult.isLeft()) {
          yield Left(responseResult.swap().getOrElse(() => throw Exception()));
        } else {
          final response = responseResult.getOrElse(() => throw Exception());
          final body = response.data;
          if (body == null) {
            yield Left(
              FailureMapper.fromObject(
                const FormatException('SSE response body is null.'),
                StackTrace.current,
              ),
            );
          } else {
            final connectedAt = DateTime.now();
            var streamFailed = false;
            await for (final item in _mapResponse<T>(
              body: body,
              mapper: mapper,
              cancelToken: attemptToken,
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
            if (connectivityInterrupted && networkAvailable) {
              retryAttempt = 0;
              continue;
            }
            if (!streamFailed && !connectivityInterrupted) {
              yield Left(
                FailureMapper.fromObject(
                  StateError('The SSE connection closed.'),
                  StackTrace.current,
                ),
              );
            }

            if (DateTime.now().difference(connectedAt) >=
                _stableConnectionDuration) {
              retryAttempt = 0;
            }
          }
        }
      } finally {
        await connectivitySubscription.cancel();
        if (!attemptToken.isCancelled) {
          attemptToken.cancel('SSE attempt completed');
        }
        if (identical(activeAttemptToken, attemptToken)) {
          activeAttemptToken = null;
        }
      }

      if (cancelToken.isCancelled) return;
      final retryImmediately = await _waitBeforeRetry(
        retryAttempt,
        (completer) => activeRetryCompleter = completer,
      );
      if (cancelToken.isCancelled) return;
      retryAttempt = retryImmediately ? 0 : _nextRetryAttempt(retryAttempt);
    }
  }

  static Stream<Either<Failure, T>> _mapResponse<T>({
    required ResponseBody body,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async* {
    try {
      await for (final value in mapper(SseParser.parse(body.stream))) {
        if (cancelToken.isCancelled) return;
        yield Right(value);
      }
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) return;
      yield Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static bool _hasNetwork(List<ConnectivityResult> results) {
    return results.any((result) => result != ConnectivityResult.none);
  }

  static int _nextRetryAttempt(int retryAttempt) {
    return retryAttempt < 5 ? retryAttempt + 1 : 5;
  }

  /// Returns true when connectivity returned, false when the backoff elapsed.
  static Future<bool> _waitBeforeRetry(
    int retryAttempt,
    void Function(Completer<bool>? completer) setActiveCompleter,
  ) async {
    final exponent = retryAttempt < 5 ? retryAttempt : 5;
    final seconds = 1 << exponent;
    final baseDelay = Duration(
      seconds: seconds < _maxRetryDelaySeconds
          ? seconds
          : _maxRetryDelaySeconds,
    );
    final jitterRange = baseDelay.inMilliseconds ~/ 4;
    final jitter = jitterRange == 0
        ? 0
        : _random.nextInt(jitterRange * 2 + 1) - jitterRange;
    final delay = Duration(
      milliseconds: (baseDelay.inMilliseconds + jitter)
          .clamp(1, _maxRetryDelaySeconds * 1000)
          .toInt(),
    );

    bool? previousNetworkAvailability;
    try {
      previousNetworkAvailability = _hasNetwork(
        await _connectivity.checkConnectivity(),
      );
    } catch (_) {
      // A connectivity event will still update the retry path when available.
    }

    final completer = Completer<bool>();
    setActiveCompleter(completer);
    final timer = Timer(delay, () {
      if (!completer.isCompleted) completer.complete(false);
    });
    final subscription = _connectivity.onConnectivityChanged.listen((results) {
      final currentNetworkAvailability = _hasNetwork(results);
      final networkWasRestored =
          previousNetworkAvailability == false && currentNetworkAvailability;
      previousNetworkAvailability = currentNetworkAvailability;
      if (networkWasRestored && !completer.isCompleted) {
        completer.complete(true);
      }
    });

    try {
      // Close the small race between the initial check and stream subscription.
      if (previousNetworkAvailability == false) {
        try {
          final isCurrentlyAvailable = _hasNetwork(
            await _connectivity.checkConnectivity(),
          );
          if (isCurrentlyAvailable && !completer.isCompleted) {
            completer.complete(true);
          }
        } catch (_) {
          // The timer and connectivity stream remain the fallback.
        }
      }
      return await completer.future;
    } finally {
      timer.cancel();
      await subscription.cancel();
      setActiveCompleter(null);
    }
  }
}
