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
  static const int maxRetryDelaySeconds = 30;
  static const Duration stableConnectionDuration = Duration(seconds: 30);
  static final Random random = Random();
  static final Connectivity connectivity = Connectivity();

  static Future<Either<Failure, Stream<Either<Failure, T>>>> listen<T>({
    required Future<Either<Failure, Response<ResponseBody>>> Function(
      CancelToken attemptToken,
    )
    request,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async {
    return Right(
      streamWithReconnect<T>(
        request: request,
        mapper: mapper,
        cancelToken: cancelToken,
      ),
    );
  }

  static Stream<Either<Failure, T>> streamWithReconnect<T>({
    required Future<Either<Failure, Response<ResponseBody>>> Function(
      CancelToken attemptToken,
    )
    request,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
  }) async* {
    int retryAttempt = 0;
    Duration? serverRetryDelay;
    CancelToken? activeAttemptToken;
    Completer<bool>? activeRetryCompleter;

    cancelToken.whenCancel.then<void>((DioException reason) {
      final CancelToken? attemptToken = activeAttemptToken;
      if (attemptToken != null && !attemptToken.isCancelled) {
        attemptToken.cancel(reason);
      }

      final Completer<bool>? retryCompleter = activeRetryCompleter;
      if (retryCompleter != null && !retryCompleter.isCompleted) {
        retryCompleter.complete(false);
      }
    });

    while (!cancelToken.isCancelled) {
      final CancelToken attemptToken = CancelToken();
      activeAttemptToken = attemptToken;
      bool connectivityInterrupted = false;
      bool networkAvailable = false;
      bool? previousNetworkAvailability;
      StreamSubscription<List<ConnectivityResult>>? connectivitySubscription;

      try {
        try {
          previousNetworkAvailability = hasNetwork(
            await connectivity.checkConnectivity(),
          );
        } on Object {
          // Backoff and request cancellation still work without this check.
        }

        if (cancelToken.isCancelled) return;

        connectivitySubscription = connectivity.onConnectivityChanged.listen((
          List<ConnectivityResult> results,
        ) {
          final bool currentNetworkAvailability = hasNetwork(results);
          final bool connectivityChanged =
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

        if (cancelToken.isCancelled) return;

        final Either<Failure, Response<ResponseBody>> responseResult =
            await request(attemptToken);
        if (cancelToken.isCancelled) return;

        if (connectivityInterrupted && networkAvailable) {
          retryAttempt = 0;
          continue;
        }

        if (responseResult.isLeft()) {
          if (!connectivityInterrupted || !attemptToken.isCancelled) {
            final Failure failure = responseResult.swap().getOrElse(
              () => throw StateError('Expected an SSE request failure'),
            );
            yield Left(failure);
          }
        } else {
          final Response<ResponseBody> response = responseResult.getOrElse(
            () => throw StateError('Expected an SSE response'),
          );
          final ResponseBody? body = response.data;
          if (body == null) {
            yield Left(
              FailureMapper.fromObject(
                const FormatException('SSE response body is null.'),
                StackTrace.current,
              ),
            );
          } else {
            final DateTime connectedAt = DateTime.now();
            bool streamFailed = false;
            await for (final Either<Failure, T> item in mapResponse<T>(
              body: body,
              mapper: mapper,
              cancelToken: attemptToken,
              onRetryDelay: (Duration retryDelay) {
                serverRetryDelay = retryDelay;
              },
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
                stableConnectionDuration) {
              retryAttempt = 0;
            }
          }
        }
      } finally {
        await connectivitySubscription?.cancel();
        if (!attemptToken.isCancelled) {
          attemptToken.cancel('SSE attempt completed');
        }
        if (identical(activeAttemptToken, attemptToken)) {
          activeAttemptToken = null;
        }
      }

      if (cancelToken.isCancelled) return;
      final bool retryImmediately = await waitBeforeRetry(
        retryAttempt: retryAttempt,
        serverRetryDelay: serverRetryDelay,
        cancelToken: cancelToken,
        setActiveCompleter: (Completer<bool>? completer) {
          activeRetryCompleter = completer;
        },
      );
      if (cancelToken.isCancelled) return;
      retryAttempt = retryImmediately ? 0 : nextRetryAttempt(retryAttempt);
    }
  }

  static Stream<Either<Failure, T>> mapResponse<T>({
    required ResponseBody body,
    required Stream<T> Function(Stream<SseEventModel> events) mapper,
    required CancelToken cancelToken,
    required void Function(Duration retryDelay) onRetryDelay,
  }) async* {
    try {
      final Stream<SseEventModel> events = SseParser.parse(
        body.stream,
        onRetry: onRetryDelay,
      );
      await for (final T value in mapper(events)) {
        if (cancelToken.isCancelled) return;
        yield Right(value);
      }
    } catch (error, stackTrace) {
      if (cancelToken.isCancelled) return;
      yield Left(FailureMapper.fromObject(error, stackTrace));
    }
  }

  static bool hasNetwork(List<ConnectivityResult> results) {
    return results.any(
      (ConnectivityResult result) => result != ConnectivityResult.none,
    );
  }

  static int nextRetryAttempt(int retryAttempt) {
    return retryAttempt < 5 ? retryAttempt + 1 : 5;
  }

  /// Returns true when connectivity returned, false when backoff elapsed.
  static Future<bool> waitBeforeRetry({
    required int retryAttempt,
    required Duration? serverRetryDelay,
    required CancelToken cancelToken,
    required void Function(Completer<bool>? completer) setActiveCompleter,
  }) async {
    final Duration delay;
    if (serverRetryDelay != null) {
      const Duration maximumDelay = Duration(seconds: maxRetryDelaySeconds);
      delay = serverRetryDelay > maximumDelay ? maximumDelay : serverRetryDelay;
    } else {
      final int exponent = retryAttempt < 5 ? retryAttempt : 5;
      final int seconds = 1 << exponent;
      final Duration baseDelay = Duration(
        seconds: seconds < maxRetryDelaySeconds
            ? seconds
            : maxRetryDelaySeconds,
      );
      final int jitterRange = baseDelay.inMilliseconds ~/ 4;
      final int jitter = jitterRange == 0
          ? 0
          : random.nextInt(jitterRange * 2 + 1) - jitterRange;
      delay = Duration(
        milliseconds: (baseDelay.inMilliseconds + jitter)
            .clamp(1, maxRetryDelaySeconds * 1000)
            .toInt(),
      );
    }

    bool? previousNetworkAvailability;
    try {
      previousNetworkAvailability = hasNetwork(
        await connectivity.checkConnectivity(),
      );
    } on Object {
      // The timer and connectivity stream remain the fallback.
    }

    if (cancelToken.isCancelled) return false;

    final Completer<bool> completer = Completer<bool>();
    setActiveCompleter(completer);
    final Timer timer = Timer(delay, () {
      if (!completer.isCompleted) completer.complete(false);
    });
    StreamSubscription<List<ConnectivityResult>>? subscription;

    try {
      try {
        subscription = connectivity.onConnectivityChanged.listen((
          List<ConnectivityResult> results,
        ) {
          final bool currentNetworkAvailability = hasNetwork(results);
          final bool networkWasRestored =
              previousNetworkAvailability == false &&
              currentNetworkAvailability;
          previousNetworkAvailability = currentNetworkAvailability;
          if (networkWasRestored && !completer.isCompleted) {
            completer.complete(true);
          }
        });
      } on Object {
        // The retry timer still bounds this wait if the stream is unavailable.
      }

      if (cancelToken.isCancelled && !completer.isCompleted) {
        completer.complete(false);
      }

      // Close the race between the initial check and stream subscription.
      if (previousNetworkAvailability == false && !completer.isCompleted) {
        try {
          final bool isCurrentlyAvailable = hasNetwork(
            await connectivity.checkConnectivity(),
          );
          if (isCurrentlyAvailable && !completer.isCompleted) {
            completer.complete(true);
          }
        } on Object {
          // The timer and connectivity stream remain the fallback.
        }
      }
      return await completer.future;
    } finally {
      timer.cancel();
      await subscription?.cancel();
      setActiveCompleter(null);
    }
  }
}
