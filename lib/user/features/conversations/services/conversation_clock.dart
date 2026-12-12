import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/use_cases/synchronize_conversation_clock_use_case.dart';

/// Shares one server-synchronized UTC clock across every open conversation.
///
/// The clock advances from a monotonic stopwatch, so changing the device wall
/// clock cannot change message timestamps after the first successful sync.
class ConversationClock {
  final SynchronizeConversationClockUseCase synchronizeConversationClockUseCase;
  final Stopwatch elapsedTime = Stopwatch()..start();

  DateTime? serverTimeAnchorUtc;
  int? elapsedTimeAnchorMicroseconds;
  int lastGeneratedTimestamp = 0;
  CancelToken? synchronizationCancelToken;
  Future<Either<Failure, DateTime>>? activeSynchronization;
  bool isDisposed = false;

  ConversationClock({required this.synchronizeConversationClockUseCase});

  bool get isSynchronized => serverTimeAnchorUtc != null;

  DateTime? get currentTimeUtc {
    final DateTime? anchorUtc = serverTimeAnchorUtc;
    final int? anchorMicroseconds = elapsedTimeAnchorMicroseconds;
    if (anchorUtc == null || anchorMicroseconds == null || isDisposed) {
      return null;
    }

    final int elapsedSinceAnchor =
        elapsedTime.elapsedMicroseconds - anchorMicroseconds;
    return anchorUtc.add(Duration(microseconds: elapsedSinceAnchor));
  }

  Future<Either<Failure, DateTime>> synchronizeIfNeeded({
    required String userId,
  }) {
    if (isDisposed) {
      return Future<Either<Failure, DateTime>>.value(
        Left(UnknownFailure(message: 'The conversation clock is closed.')),
      );
    }

    final DateTime? currentTime = currentTimeUtc;
    if (currentTime != null) {
      return Future<Either<Failure, DateTime>>.value(Right(currentTime));
    }

    final Future<Either<Failure, DateTime>>? currentSynchronization =
        activeSynchronization;
    if (currentSynchronization != null) return currentSynchronization;

    final CancelToken token = CancelToken();
    synchronizationCancelToken = token;
    late final Future<Either<Failure, DateTime>> synchronization;
    synchronization = synchronizeServerTime(userId, token).whenComplete(() {
      if (identical(activeSynchronization, synchronization)) {
        activeSynchronization = null;
        synchronizationCancelToken = null;
      }
    });
    activeSynchronization = synchronization;
    return synchronization;
  }

  Future<Either<Failure, DateTime>> synchronizeServerTime(
    String userId,
    CancelToken token,
  ) async {
    final int requestStartedAt = elapsedTime.elapsedMicroseconds;
    final Either<Failure, DateTime> result =
        await synchronizeConversationClockUseCase.call(
          userId: userId,
          cancelToken: token,
        );
    final int requestCompletedAt = elapsedTime.elapsedMicroseconds;

    if (isDisposed || token.isCancelled) {
      return Left(
        UnknownFailure(message: 'The conversation clock sync was cancelled.'),
      );
    }
    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a conversation clock failure.'),
        ),
      );
    }

    final DateTime trustedServerTime = result
        .getOrElse(() => throw StateError('Expected a server UTC timestamp.'))
        .toUtc();
    serverTimeAnchorUtc = trustedServerTime;
    elapsedTimeAnchorMicroseconds =
        requestStartedAt + (requestCompletedAt - requestStartedAt) ~/ 2;
    lastGeneratedTimestamp = 0;

    final DateTime? synchronizedTime = currentTimeUtc;
    if (synchronizedTime == null) {
      return Left(
        UnknownFailure(message: 'The conversation clock did not start.'),
      );
    }
    return Right(synchronizedTime);
  }

  DateTime? nextTimestamp() {
    final DateTime? currentTime = currentTimeUtc;
    if (currentTime == null) return null;

    int latestTimestamp = lastGeneratedTimestamp;

    final int currentTimestamp = currentTime.millisecondsSinceEpoch;
    final int nextTimestamp = currentTimestamp > latestTimestamp
        ? currentTimestamp
        : latestTimestamp + 1;
    lastGeneratedTimestamp = nextTimestamp;
    return DateTime.fromMillisecondsSinceEpoch(nextTimestamp, isUtc: true);
  }

  void dispose() {
    isDisposed = true;
    synchronizationCancelToken?.cancel();
    synchronizationCancelToken = null;
    activeSynchronization = null;
    elapsedTime.stop();
  }
}
