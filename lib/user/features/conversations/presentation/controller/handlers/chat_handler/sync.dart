part of '../chat_handler.dart';

// شرح: التقدم في صفحات الاستدراك حتى الوصول للمؤشر المطلوب أو ظهور فشل يحتاج إعادة المحاولة.
// خطوة محددة من catchUpIncomingMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
extension CatchUpIncomingUntilTargetPart on ChatHandler {
  Future<bool> _catchUpIncomingUntilTarget(
    String userId,
    String partnerId,
    int requestId,
    CancelToken token,
  ) async {
    while (!cubit.isClosed &&
        !token.isCancelled &&
        requestId == startRequestId) {
      final cursor = incomingStreamCursor;
      final target = incomingCatchUpTarget;
      if (cursor == null ||
          target == null ||
          compareCursors(cursor, target) >= 0) {
        incomingCatchUpTarget = null;
        break;
      }
      final result = await _fetchIncomingCatchUpPage(
        userId,
        partnerId,
        cursor,
        token,
      );
      if (cubit.isClosed || token.isCancelled || requestId != startRequestId) {
        return false;
      }
      if (result.isLeft()) {
        final failure = result.fold(
          (value) => value,
          (_) => throw StateError(''),
        );
        _emitIncomingCatchUpFailure(failure);
        return true;
      }
      final page = result.getOrElse(() => throw StateError(''));
      if (_processIncomingCatchUpPage(page, cursor, target, partnerId)) break;
    }
    return false;
  }
}

// شرح: عرض فشل استدراك الرسائل وتحديث حالة الاتصال مع الإبقاء على الرسائل المحملة إن وجدت.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
extension EmitIncomingCatchUpFailurePart on ChatHandler {
  void _emitIncomingCatchUpFailure(Failure failure) {
    cubit.emit(
      cubit.state.copyWith(
        loadingState: isInitialStartSyncing || hasRetainedMessages
            ? cubit.state.loadingState
            : FailureLoading(failure.message),
        connectionStatus: isNetworkFailure(failure)
            ? ChatConnectionStatus.disconnected
            : ChatConnectionStatus.connecting,
      ),
    );
  }
}

// شرح: إعادة محاولة جلب صفحة الرسائل الواردة حتى ثلاث مرات مع انتظار متزايد، وإيقاف الانتظار فور إلغاء الطلب.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
extension FetchIncomingCatchUpPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>> _fetchIncomingCatchUpPage(
    String userId,
    String partnerId,
    ChatPaginationCursor cursor,
    CancelToken token,
  ) async {
    late Either<Failure, ChatPage> result;
    for (var attempt = 0; attempt < 3; attempt++) {
      if (token.isCancelled || cubit.isClosed) {
        return Left(UnknownFailure(message: 'Incoming catch-up was cancelled'));
      }
      try {
        result = await getNewerMessagesUseCase.call(
          messageOwnerId: userId,
          conversationId: cubit.conversationId,
          senderId: partnerId,
          cursor: cursor,
          cancelToken: token,
        );
      } catch (error, stackTrace) {
        result = Left(FailureMapper.fromObject(error, stackTrace));
      }
      if (result.isRight()) return result;
      if (attempt < 2) {
        await Future.any<void>([
          Future<void>.delayed(Duration(seconds: 1 << attempt)),
          token.whenCancel.then<void>((_) {}),
        ]);
      }
    }
    return result;
  }
}

// شرح: تنظيف رمز الاستدراك الحالي، ثم جدولة إعادة المحاولة أو متابعة الاستدراك إذا بقيت رسائل.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
extension FinishIncomingCatchUpPart on ChatHandler {
  void _finishIncomingCatchUp(int requestId, CancelToken token, bool failed) {
    if (identical(incomingCatchUpCancelToken, token)) {
      incomingCatchUpCancelToken = null;
    }
    if (requestId != startRequestId) {
      return;
    }
    isCatchingUpIncoming = false;
    final cursor = incomingStreamCursor;
    final target = incomingCatchUpTarget;
    if (cubit.isClosed ||
        cursor == null ||
        target == null ||
        compareCursors(target, cursor) <= 0) {
      return;
    }
    if (failed) {
      incomingCatchUpRetryTimer?.cancel();
      incomingCatchUpRetryTimer = Timer(
        const Duration(seconds: 5),
        () => unawaited(catchUpIncomingMessages()),
      );
      return;
    }
    if (!cubit.state.isLoadingOlder) {
      unawaited(catchUpIncomingMessages());
    }
  }
}

// شرح: دمج صفحة الاستدراك وتحديث المؤشر، ثم تحديد ما إذا كان الاستدراك اكتمل أو يحتاج صفحة أخرى.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
extension ProcessIncomingCatchUpPagePart on ChatHandler {
  bool _processIncomingCatchUpPage(
    ChatPage page,
    ChatPaginationCursor cursor,
    ChatPaginationCursor target,
    String partnerId,
  ) {
    final presentationMessages = cubit.state.messages.toList();
    final addedCount = mergePage(
      page,
      senderId: partnerId,
      candidates: <MessageEntity>[],
      presentationMessages: presentationMessages,
      showNewMessagesInPresentation: true,
    );
    if (addedCount > 0 &&
        !isInitialStartSyncing &&
        initialIncomingSnapshotReady == null) {
      statusHandler.onIncomingMessageReceived();
    }
    if (page.nextCursor == null ||
        compareCursors(page.nextCursor!, cursor) <= 0) {
      incomingStreamCursor = target;
      incomingCatchUpTarget = null;
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
      return true;
    }
    incomingStreamCursor = page.nextCursor;
    if (addedCount > 0 || page.items.isNotEmpty) {
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
    }
    if (!page.hasMore) {
      final latestTarget = incomingCatchUpTarget;
      if (latestTarget == null ||
          compareCursors(latestTarget, incomingStreamCursor!) <= 0) {
        incomingCatchUpTarget = null;
        return true;
      }
    }
    return false;
  }
}

// يستنى الاستدراك الحالي أو يبدأ استدراك الهدف المحفوظ حتى لا تنتهي دفعة الرسائل قبله.
extension WaitForIncomingCatchUpPart on ChatHandler {
  bool get hasPendingIncomingCatchUp {
    final cursor = incomingStreamCursor;
    final target = incomingCatchUpTarget;
    return isCatchingUpIncoming ||
        (cursor != null &&
            target != null &&
            compareCursors(target, cursor) > 0);
  }

  Future<bool> waitForIncomingCatchUpToSettle() async {
    while (!cubit.isClosed) {
      final activeCatchUp = incomingCatchUpCompleter;
      if (activeCatchUp != null) {
        await activeCatchUp.future;
        if (incomingCatchUpRetryTimer != null) return false;
        continue;
      }

      final cursor = incomingStreamCursor;
      final target = incomingCatchUpTarget;
      if (cursor == null ||
          target == null ||
          compareCursors(target, cursor) <= 0) {
        return true;
      }

      incomingCatchUpRetryTimer?.cancel();
      incomingCatchUpRetryTimer = null;
      await catchUpIncomingMessages();
      if (incomingCatchUpRetryTimer != null) return false;
    }
    return false;
  }
}

// شرح: يبدأ استدراك الرسائل الواردة ويجهز رمز إلغاء خاصًا به.
// حلقة الصفحات والتنظيف النهائي منفصلان، وتظل هنا إدارة بداية العملية ونهايتها فقط.
extension CatchUpIncomingMessagesPart on ChatHandler {
  Future<void> catchUpIncomingMessages() async {
    final userId = currentUserId;
    final partnerId = otherUserId;
    final requestId = startRequestId;
    if (cubit.isClosed ||
        userId.isEmpty ||
        partnerId == null ||
        partnerId.isEmpty ||
        incomingStreamCursor == null) {
      return;
    }
    if (isCatchingUpIncoming) {
      return;
    }
    isCatchingUpIncoming = true;
    final completer = Completer<void>();
    incomingCatchUpCompleter = completer;
    final token = CancelToken();
    incomingCatchUpCancelToken = token;
    var failed = false;
    try {
      failed = await _catchUpIncomingUntilTarget(
        userId,
        partnerId,
        requestId,
        token,
      );
    } finally {
      _finishIncomingCatchUp(requestId, token, failed);
      if (identical(incomingCatchUpCompleter, completer)) {
        incomingCatchUpCompleter = null;
      }
      if (!completer.isCompleted) completer.complete();
    }
  }
}

// شرح: هذا الملف مسؤول عن Compare Cursors داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension CompareCursorsPart on ChatHandler {
  int compareCursors(ChatPaginationCursor a, ChatPaginationCursor b) {
    final cmp = a.timestamp.compareTo(b.timestamp);
    return cmp != 0 ? cmp : a.key.compareTo(b.key);
  }
}

// شرح: هذا الملف مسؤول عن Latest Incoming Submitted Cursor داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension LatestIncomingSubmittedCursorPart on ChatHandler {
  ChatPaginationCursor? latestIncomingSubmittedCursor({
    Iterable<MessageEntity>? messages,
  }) {
    final incomingMessages = (messages ?? retainedMessages)
        .where((msg) => msg.senderId != currentUserId)
        .toList(growable: false);
    return latestSubmittedCursor(incomingMessages);
  }
}

// شرح: هذا الملف مسؤول عن Latest Submitted Cursor داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension LatestSubmittedCursorPart on ChatHandler {
  ChatPaginationCursor? latestSubmittedCursor(
    Iterable<MessageEntity> messages,
  ) {
    ChatPaginationCursor? latest;
    for (final msg in messages) {
      final cursor = ChatPaginationCursor(
        timestamp: msg.submittedAt.millisecondsSinceEpoch,
        key: msg.id,
      );
      if (latest == null || compareCursors(cursor, latest) > 0) {
        latest = cursor;
      }
    }
    return latest;
  }
}

// شرح: هذا الملف مسؤول عن Queue Incoming Catch Up داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension QueueIncomingCatchUpPart on ChatHandler {
  void queueIncomingCatchUp(ChatPaginationCursor target) {
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    final current = incomingCatchUpTarget;
    if (current == null || compareCursors(target, current) > 0) {
      incomingCatchUpTarget = target;
    }
    if (!isCatchingUpIncoming && !cubit.state.isLoadingOlder) {
      unawaited(catchUpIncomingMessages());
    }
  }
}
