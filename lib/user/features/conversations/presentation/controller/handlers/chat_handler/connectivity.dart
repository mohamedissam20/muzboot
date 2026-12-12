part of '../chat_handler.dart';

// شرح: هذا الملف مسؤول عن _handle Network Restored داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension HandleNetworkRestoredPart on ChatHandler {
  Future<void> _handleNetworkRestored() async {
    if (cubit.isClosed) return;

    // Reopen the chat subscriptions and catch up messages missed while offline.
    await reconnect();
  }
}

// شرح: هذا الملف مسؤول عن _has Network داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension HasNetworkPart on ChatHandler {
  bool _hasNetwork(List<ConnectivityResult> results) =>
      results.any((result) => result != ConnectivityResult.none);
}

// شرح: هذا الملف مسؤول عن _watch Connectivity داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension WatchConnectivityPart on ChatHandler {
  Future<void> _watchConnectivity() async {
    final connectivity = Connectivity();
    try {
      isNetworkAvailable = _hasNetwork(await connectivity.checkConnectivity());
    } catch (_) {
      // The SSE retry loop still works if the platform connectivity check fails.
    }

    if (cubit.isClosed) return;
    connectivitySubscription = connectivity.onConnectivityChanged.listen((
      results,
    ) {
      final isAvailable = _hasNetwork(results);
      final networkWasRestored = isNetworkAvailable == false && isAvailable;
      isNetworkAvailable = isAvailable;
      if (networkWasRestored) unawaited(_handleNetworkRestored());
    });
  }
}

// شرح: هذا الملف مسؤول عن Reconnect داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension ReconnectPart on ChatHandler {
  Future<void> reconnect() async {
    if (cubit.isClosed) return;

    if (!hasRetainedMessages) {
      await start();
      return;
    }

    final currentRequestId = ++startRequestId;
    cubit.emit(
      cubit.state.copyWith(connectionStatus: ChatConnectionStatus.connecting),
    );

    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    isCatchingUpIncoming = false;

    final partnerId = otherUserId;
    final userId = currentUserId;
    if (partnerId == null || partnerId.isEmpty || userId.isEmpty) {
      await start();
      return;
    }

    if (!conversationClock.isSynchronized) {
      final Either<Failure, DateTime> clockResult = await conversationClock
          .synchronizeIfNeeded(userId: userId);
      if (cubit.isClosed || currentRequestId != startRequestId) return;
      if (clockResult.isLeft()) {
        final Failure failure = clockResult.swap().getOrElse(
          () => throw StateError('Expected a conversation clock failure.'),
        );
        showToast(text: failure.message, state: ToastStates.error);
      }
    }

    await connectIncomingMessageStream(partnerId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;
    await connectOwnMessageStatusStream(partnerId, userId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final latestCursor = latestIncomingSubmittedCursor();
    if (latestCursor != null) {
      queueIncomingCatchUp(latestCursor);
    }
  }
}

// شرح: هذا الملف مسؤول عن Update Typing داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension UpdateTypingPart on ChatHandler {
  void updateTyping(String value) => statusHandler.updateTyping(value);
}
