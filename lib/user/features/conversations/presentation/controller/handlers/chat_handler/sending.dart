part of '../chat_handler.dart';

// شرح: هذا الملف ينسق إعادة إرسال رسالة محفوظة: يتحقق من هوية الطرفين، يجهز الرسالة، يحفظ تحديثها محليًا ثم يرسلها.
// تجهيز الرسالة والحفظ والإرسال الفعلي مقسمة لخطوات صغيرة في المجلد نفسه.
extension PrivateAttemptMessageSendPart on ChatHandler {
  Future<void> _attemptMessageSend(MessageEntity message, String key) async {
    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (cubit.isClosed ||
        senderId.isEmpty ||
        recipientId == null ||
        recipientId.isEmpty) {
      return;
    }
    final pending = _prepareMessageForSend(senderId, key);
    if (pending == null) return;
    if (!await _persistMessageBeforeSend(pending, recipientId, key) ||
        cubit.isClosed) {
      return;
    }
    await _sendPreparedMessage(pending, recipientId, key);
  }
}

// شرح: حفظ حالة الرسالة المعلقة محليًا قبل الإرسال، وعرض الفشل إذا تعذر الحفظ.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
extension PersistMessageBeforeSendPart on ChatHandler {
  Future<bool> _persistMessageBeforeSend(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final failure = await persistPendingMessage(message, recipientId);
    if (failure == null) return true;
    final current = findStoredMessage(key);
    if (current != null) {
      storeMessage(current.copyWith(isPending: false, isFailed: true));
    }
    emitMessages(loadingState: SuccessfulLoading());
    showToast(
      text: 'Could not save the message locally: $failure',
      state: ToastStates.error,
    );
    return false;
  }
}

// شرح: التحقق من أن الرسالة ما زالت تخص المستخدم، وإعادة ضبط مؤقتها وتجهيزها كرسالة قيد الإرسال.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
extension PrepareMessageForSendPart on ChatHandler {
  MessageEntity? _prepareMessageForSend(String senderId, String key) {
    final latest = findStoredMessage(key);
    if (latest == null || latest.senderId != senderId) return null;
    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    final pending = latest.copyWith(isPending: true, isFailed: false);
    storeMessage(pending);
    return pending;
  }
}

// شرح: إرسال الرسالة الجاهزة للخادم، وضبط مهلة الفشل والتعامل مع النجاح أو الرفض أو الاستثناء.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
extension SendPreparedMessagePart on ChatHandler {
  Future<void> _sendPreparedMessage(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final token = CancelToken();
    sendCancelTokens[key] = token;
    emitMessages(loadingState: SuccessfulLoading());
    sendFailureTimers[key] = Timer(
      ChatHandler.sendFailureDelay,
      () => markMessageSendFailed(key),
    );
    final Either<Failure, MessageEntity> result = await sendMessageUseCase.call(
      conversationId: cubit.conversationId,
      recipientId: recipientId,
      message: message,
      cancelToken: token,
    );
    if (cubit.isClosed || token.isCancelled) return;
    result.fold(
      (_) => markMessageSendFailed(key),
      (sent) => markMessageSendSucceeded(key: key, message: sent),
    );
  }
}

// شرح: هذا الملف مسؤول عن Attempt Message Send داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension AttemptMessageSendPart on ChatHandler {
  Future<void> attemptMessageSend(MessageEntity message) async {
    final key = cacheKey(message);
    if (!sendInFlightKeys.add(key)) return;

    try {
      await _attemptMessageSend(message, key);
    } finally {
      sendInFlightKeys.remove(key);
    }
  }
}

// شرح: هذا الملف مسؤول عن Create Message Id داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension CreateMessageIdPart on ChatHandler {
  String createMessageId(int createdAtMs) {
    final randomPart = List.generate(
      32,
      (_) => ChatHandler.random.nextInt(16).toRadixString(16),
    ).join();
    return '$createdAtMs-$randomPart';
  }
}

// شرح: هذا الملف مسؤول عن Discard Pending Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension DiscardPendingMessagesPart on ChatHandler {
  void discardPendingMessages(Iterable<String> messageIds) {
    final ids = messageIds.toSet().toList(growable: false);
    if (ids.isEmpty || currentUserId.isEmpty) return;
    unawaited(
      pendingMessagesLocalDataSource
          .deleteMany(
            accountId: currentUserId,
            conversationId: cubit.conversationId,
            messageIds: ids,
          )
          .catchError((_) {}),
    );
  }
}

// شرح: هذا الملف مسؤول عن Is Network Failure داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension IsNetworkFailurePart on ChatHandler {
  bool isNetworkFailure(Failure failure) {
    final msg = failure.message.toLowerCase();
    return failure.code == 'network' ||
        msg.contains('network') ||
        msg.contains('connection') ||
        msg.contains('socket') ||
        msg.contains('internet') ||
        msg.contains('offline');
  }
}

// شرح: هذا الملف مسؤول عن Mark Message Send Failed داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension MarkMessageSendFailedPart on ChatHandler {
  void markMessageSendFailed(String key) {
    if (cubit.isClosed) return;
    final message = findStoredMessage(key);
    if (message == null || !message.isPending) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    final failedMessage = message.copyWith(isPending: false, isFailed: true);
    storeMessage(failedMessage);
    final recipientId = otherUserId;
    if (recipientId != null && recipientId.isNotEmpty) {
      unawaited(() async {
        await persistPendingMessage(failedMessage, recipientId);
      }());
    }
    emitMessages(loadingState: SuccessfulLoading());
  }
}

// شرح: هذا الملف مسؤول عن Mark Message Send Succeeded داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension MarkMessageSendSucceededPart on ChatHandler {
  void markMessageSendSucceeded({
    required String key,
    required MessageEntity message,
  }) {
    final currentMessage = findStoredMessage(key);
    if (currentMessage == null) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    storeMessage(
      mergeMessage(
        message,
        currentMessage,
      ).copyWith(isPending: false, isFailed: false),
    );
    discardPendingMessages([message.id]);
    emitMessages(loadingState: SuccessfulLoading());
  }
}

// شرح: هذا الملف مسؤول عن Persist Pending Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension PersistPendingMessagePart on ChatHandler {
  Future<String?> persistPendingMessage(
    MessageEntity message,
    String recipientId,
  ) async {
    try {
      await pendingMessagesLocalDataSource.save(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        recipientId: recipientId,
        message: message,
      );
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }
}

// شرح: هذا الملف مسؤول عن Retry Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension RetryMessagePart on ChatHandler {
  void retryMessage(MessageEntity message) {
    if (cubit.isClosed || !message.isFailed) return;
    final key = cacheKey(message);
    final loadedMessage = findStoredMessage(key);
    if (loadedMessage == null || !loadedMessage.isFailed) return;
    unawaited(attemptMessageSend(loadedMessage));
  }
}

// شرح: إنشاء رسالة محلية مؤقتة بالوقت والمعرف والنوع المحدد قبل طلب الخادم.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
extension CreateOptimisticMessagePart on ChatHandler {
  MessageEntity _createOptimisticMessage(
    String content,
    MessageType type,
    String senderId,
    DateTime createdAt,
  ) => MessageModel(
    id: createMessageId(createdAt.millisecondsSinceEpoch),
    content: content,
    type: type,
    senderId: senderId,
    createdAt: createdAt,
    postedAt: createdAt,
    deliveredAt: null,
    isSeen: false,
    isPending: true,
  );
}

// شرح: حفظ الرسالة محليًا قبل إرسالها، وتحويلها إلى failed وإظهار التنبيه إذا فشل الحفظ.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
extension PersistOptimisticMessagePart on ChatHandler {
  Future<bool> _persistOptimisticMessage(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final failure = await persistPendingMessage(message, recipientId);
    if (failure == null) return true;
    if (!cubit.isClosed) {
      storeMessage(message.copyWith(isPending: false, isFailed: true));
      emitMessages(loadingState: SuccessfulLoading());
      showToast(
        text: 'Could not save the message locally: $failure',
        state: ToastStates.error,
      );
    }
    return false;
  }
}

// شرح: إضافة الرسالة المؤقتة لقائمة العرض فورًا.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
extension StoreOptimisticMessagePart on ChatHandler {
  String _storeOptimisticMessage(MessageEntity message) {
    final key = cacheKey(message);
    storeMessage(message, showIfUnknown: true);
    emitMessages(loadingState: SuccessfulLoading());
    return key;
  }
}

// شرح: هذا الملف ينسق إرسال رسالة جديدة: يتحقق من المدخلات، ينشئ نسخة متفائلة، يحفظها محليًا، ثم يبدأ طلب الإرسال.
// إنشاء الرسالة وإظهارها وحفظها خطوات صغيرة في ملفات مجاورة.
extension SendMessagePart on ChatHandler {
  Future<void> sendMessage({
    required String content,
    MessageType type = MessageType.text,
  }) async {
    final trimmed = content.trim();
    if (trimmed.isEmpty || cubit.isClosed) return;
    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (senderId.isEmpty || recipientId == null || recipientId.isEmpty) {
      showToast(
        text: 'Could not identify the conversation member',
        state: ToastStates.error,
      );
      return;
    }
    DateTime? trustedTimestamp = nextConversationTimestamp();
    if (trustedTimestamp == null) {
      final Either<Failure, DateTime> synchronizationResult =
          await conversationClock.synchronizeIfNeeded(userId: senderId);
      if (cubit.isClosed) return;
      if (synchronizationResult.isLeft()) {
        final Failure failure = synchronizationResult.swap().getOrElse(
          () => throw StateError('Expected a conversation clock failure.'),
        );
        showToast(text: failure.message, state: ToastStates.error);
        return;
      }
      trustedTimestamp = nextConversationTimestamp();
    }
    if (trustedTimestamp == null) {
      showToast(
        text: 'A trusted message time is not available yet.',
        state: ToastStates.error,
      );
      return;
    }
    final DateTime createdAt = trustedTimestamp;
    statusHandler.updateTyping('');
    final message = _createOptimisticMessage(
      trimmed,
      type,
      senderId,
      createdAt,
    );
    final key = _storeOptimisticMessage(message);
    if (!await _persistOptimisticMessage(message, recipientId, key) ||
        cubit.isClosed) {
      return;
    }
    unawaited(attemptMessageSend(message));
  }
}
