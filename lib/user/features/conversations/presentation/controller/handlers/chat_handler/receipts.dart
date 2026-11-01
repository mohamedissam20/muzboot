part of '../chat_handler.dart';

// شرح: هذا الملف مسؤول عن Mark Message Locally Seen داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension MarkMessageLocallySeenPart on ChatHandler {
  void markMessageLocallySeen(String key) {
    if (cubit.isClosed) return;
    final message = findStoredMessage(key);
    if (message == null || message.isSeen) return;

    storeMessage(message.copyWith(isSeen: true));
    emitMessages(loadingState: SuccessfulLoading());
  }
}

// شرح: تنفيذ طلب إيصال التسليم أو القراءة مع ثلاث محاولات، ثم إزالة رمز العملية عند انتهائها.
// خطوة صغيرة منفصلة ضمن markReceipt، وتستعمل بيانات ChatHandler الحالية كما هي.
extension RetryReceiptUpdatePart on ChatHandler {
  Future<void> _retryReceiptUpdate({
    required String viewerId,
    required String senderId,
    required String messageId,
    required String key,
    required bool markSeen,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required String actionKey,
    required CancelToken token,
  }) async {
    try {
      for (var attempt = 0; attempt < 3; attempt++) {
        if (cubit.isClosed || token.isCancelled) return;
        final succeeded = await _tryReceiptUpdateOnce(
          viewerId: viewerId,
          senderId: senderId,
          messageId: messageId,
          markDeliveredAt: markDeliveredAt,
          deliveredAt: deliveredAt,
          markSeen: markSeen,
          token: token,
        );
        if (succeeded) {
          if (markSeen) markMessageLocallySeen(key);
          return;
        }
        if (attempt == 2 || token.isCancelled) return;
        await Future<void>.delayed(Duration(seconds: 1 << attempt));
      }
    } finally {
      if (identical(receiptTokens[actionKey], token)) {
        receiptTokens.remove(actionKey);
      }
    }
  }
}

// شرح: تنفيذ محاولة واحدة لتحديث إيصال القراءة أو التسليم، وتحويل الخطأ إلى نتيجة فشل قابلة لإعادة المحاولة.
// وظيفة فرعية صغيرة من markReceipt لتسهيل متابعة التنفيذ.
extension TryReceiptUpdateOncePart on ChatHandler {
  Future<bool> _tryReceiptUpdateOnce({
    required String viewerId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken token,
  }) async {
    try {
      final result = await updateMessageReceiptUseCase.call(
        viewerId: viewerId,
        conversationId: cubit.conversationId,
        senderId: senderId,
        messageId: messageId,
        markDeliveredAt: markDeliveredAt,
        deliveredAt: deliveredAt,
        markSeen: markSeen,
        cancelToken: token,
      );
      return result.fold((_) => false, (value) => value);
    } catch (_) {
      return false;
    }
  }
}

// شرح: هذا الملف يتحقق من صلاحية تحديث الإيصال ويجهز رمز الطلب، ثم يفوض المحاولات لشغل منفصل.
// بذلك تبقى هذه الميثود مسؤولة عن بدء العملية فقط.
extension MarkReceiptPart on ChatHandler {
  void markReceipt({required MessageEntity message, required bool markSeen}) {
    final viewerId = currentUserId;
    final senderId = message.senderId;
    if (viewerId.isEmpty || senderId.isEmpty || senderId == viewerId) return;
    final key = cacheKey(message);
    final actionKey = '$key/${markSeen ? 'seen' : 'delivered'}';
    if (receiptTokens.containsKey(actionKey)) return;
    final markDeliveredAt = markSeen ? message.deliveredAt == null : true;
    final deliveredAt = markDeliveredAt
        ? DateTime.fromMillisecondsSinceEpoch(_nextLocalTimelineTimestamp())
        : null;
    final token = CancelToken();
    receiptTokens[actionKey] = token;
    unawaited(
      _retryReceiptUpdate(
        viewerId: viewerId,
        senderId: senderId,
        messageId: message.id,
        key: key,
        markSeen: markSeen,
        markDeliveredAt: markDeliveredAt,
        deliveredAt: deliveredAt,
        actionKey: actionKey,
        token: token,
      ),
    );
  }
}

// شرح: هذا الملف مسؤول عن Update Incoming Receipt داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension UpdateIncomingReceiptPart on ChatHandler {
  void updateIncomingReceipt(MessageEntity message) {
    if (message.senderId == currentUserId) return;
    if (isViewingLatest && !message.isSeen) {
      markReceipt(message: message, markSeen: true);
    } else if (message.deliveredAt == null) {
      markReceipt(message: message, markSeen: false);
    }
  }
}

// شرح: هذا الملف مسؤول عن Update Viewing Latest داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension UpdateViewingLatestPart on ChatHandler {
  void updateViewingLatest(bool isViewingLatestValue) {
    if (cubit.isClosed || isViewingLatest == isViewingLatestValue) return;
    isViewingLatest = isViewingLatestValue;
    if (!isViewingLatestValue) return;

    for (final message in cubit.state.messages) {
      if (message.senderId != currentUserId && !message.isSeen) {
        markReceipt(message: message, markSeen: true);
      }
    }
  }
}
