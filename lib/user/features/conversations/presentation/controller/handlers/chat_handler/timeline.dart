part of '../chat_handler.dart';

// شرح: هذا الملف مسؤول عن _next Local Timeline Timestamp داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension NextLocalTimelineTimestampPart on ChatHandler {
  int _nextLocalTimelineTimestamp() {
    final lowerBounds = retainedMessages.map((message) {
      // Both timestamps are recorded on this device for this user's view:
      // createdAt for outgoing messages, deliveredAt for incoming ones.
      return message.senderId == currentUserId
          ? message.createdAt.millisecondsSinceEpoch
          : message.deliveredAt?.millisecondsSinceEpoch ?? 0;
    });
    return localTimelineClock.next(
      now: DateTime.now(),
      lowerBounds: lowerBounds,
    );
  }
}

// شرح: هذا الملف مسؤول عن Cache Key داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension CacheKeyPart on ChatHandler {
  String cacheKey(MessageEntity message) => '${message.senderId}/${message.id}';
}

// شرح: هذا الملف مسؤول عن Display Order داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension DisplayOrderPart on ChatHandler {
  int displayOrder(MessageEntity message) {
    return MessageTimelineOrder.timestampFor(message, currentUserId);
  }
}

// شرح: هذا الملف مسؤول عن Emit Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension EmitMessagesPart on ChatHandler {
  void emitMessages({
    List<MessageEntity>? messages,
    LoadingState? loadingState,
    bool? isLoadingOlder,
    ChatConnectionStatus? connectionStatus,
  }) {
    if (cubit.isClosed) return;
    final sorted = sortMessages(messages ?? cubit.state.messages);
    final effectiveLoadingState =
        isInitialStartSyncing && loadingState is SuccessfulLoading
        ? null
        : loadingState;

    cubit.emit(
      cubit.state.copyWith(
        messages: sorted,
        loadingState: effectiveLoadingState,
        isLoadingOlder: isLoadingOlder,
        connectionStatus: connectionStatus ?? cubit.state.connectionStatus,
      ),
    );
  }
}

// شرح: هذا الملف مسؤول عن Merge Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension MergeMessagePart on ChatHandler {
  MessageEntity mergeMessage(
    MessageEntity incomingMessage,
    MessageEntity? currentMessage,
  ) {
    if (currentMessage == null) return incomingMessage;

    final inDelivered = incomingMessage.deliveredAt;
    final curDelivered = currentMessage.deliveredAt;
    final deliveredAt = inDelivered == null
        ? curDelivered
        : (curDelivered == null || inDelivered.isAfter(curDelivered)
              ? inDelivered
              : curDelivered);

    final submittedAt =
        incomingMessage.submittedAt.isAfter(currentMessage.submittedAt)
        ? incomingMessage.submittedAt
        : currentMessage.submittedAt;

    return incomingMessage.copyWith(
      deliveredAt: deliveredAt,
      submittedAt: submittedAt,
      isSeen: incomingMessage.isSeen || currentMessage.isSeen,
      isPending: false,
      isFailed: false,
    );
  }
}

// شرح: تحويل عنصر واحد من الصفحة ودمجه، مع تطبيق قاعدة إخفاء الوارد غير المستلم وإزالة حالة الرسائل الصادرة المؤكدة.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
extension MergePageItemPart on ChatHandler {
  int _mergePageItem(
    ChatPageItem item,
    String senderId,
    List<MessageEntity> incoming,
    List<String> confirmedOutgoingIds,
    List<MessageEntity> candidates,
    List<MessageEntity> presentationMessages,
    bool showNewMessagesInPresentation,
  ) {
    try {
      final data = Map<String, dynamic>.from(item.data)
        ..[MessageModel.idEndPoint] = item.id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => senderId);
      final message = MessageModel.fromJson(data);
      final key = cacheKey(message);
      final candidateIndex = candidates.indexWhere(
        (current) => cacheKey(current) == key,
      );
      final presentationIndex = presentationMessages.indexWhere(
        (current) => cacheKey(current) == key,
      );
      final previous = candidateIndex >= 0
          ? candidates[candidateIndex]
          : presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key] ?? findStoredMessage(key);
      final merged = mergeMessage(message, previous);
      if (senderId != currentUserId && merged.deliveredAt == null) {
        updateIncomingReceipt(merged);
        return 0;
      }
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = merged;
      } else if (candidateIndex >= 0) {
        candidates[candidateIndex] = merged;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = merged;
      } else if (showNewMessagesInPresentation) {
        presentationMessages.add(merged);
      } else {
        candidates.add(merged);
      }
      if (senderId == currentUserId) {
        confirmedOutgoingIds.add(message.id);
        if (previous?.isPending == true || previous?.isFailed == true) {
          sendFailureTimers.remove(key)?.cancel();
          sendCancelTokens.remove(key)?.cancel();
        }
        return 0;
      }
      incoming.add(merged);
      return previous == null ? 1 : 0;
    } catch (_) {
      return 0;
    }
  }
}

// شرح: ترتيب الرسائل الواردة من الصفحة ثم تحديث إيصالاتها بعد اكتمال الدمج.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
extension SortAndMarkPageIncomingPart on ChatHandler {
  void _sortAndMarkPageIncoming(List<MessageEntity> incoming) {
    incoming.sort((a, b) {
      final result = a.submittedAt.compareTo(b.submittedAt);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
    for (final message in incoming) {
      updateIncomingReceipt(message);
    }
  }
}

// شرح: هذا الملف ينسق دمج صفحة واحدة في قائمة المرشحين. يفوض كل سجل والإيصالات لوظائف مستقلة.
// يدمج الصفحة في قائمة مؤقتة يملكها المستدعي، ويحسب الرسائل الواردة الجديدة.
extension MergePagePart on ChatHandler {
  int mergePage(
    ChatPage page, {
    required String senderId,
    required List<MessageEntity> candidates,
    required List<MessageEntity> presentationMessages,
    bool showNewMessagesInPresentation = false,
  }) {
    final incoming = <MessageEntity>[];
    final confirmedOutgoingIds = <String>[];
    var addedCount = 0;
    for (final item in page.items) {
      addedCount += _mergePageItem(
        item,
        senderId,
        incoming,
        confirmedOutgoingIds,
        candidates,
        presentationMessages,
        showNewMessagesInPresentation,
      );
    }
    discardPendingMessages(confirmedOutgoingIds);
    _sortAndMarkPageIncoming(incoming);
    return addedCount;
  }
}

// الرسائل المعروضة تعيش في cubit.state.messages.
// هذا المخزن يحتفظ فقط بالرسائل الأقدم الجاهزة للدفعة التالية من الـpagination.
extension MessageStorePart on ChatHandler {
  Iterable<MessageEntity> get retainedMessages sync* {
    yield* cubit.state.messages;
    yield* paginationBuffer.values;
  }

  bool get hasRetainedMessages =>
      cubit.state.messages.isNotEmpty || paginationBuffer.isNotEmpty;

  MessageEntity? findStoredMessage(
    String key, {
    List<MessageEntity>? presentationMessages,
  }) {
    for (final message in presentationMessages ?? cubit.state.messages) {
      if (cacheKey(message) == key) return message;
    }
    return paginationBuffer[key];
  }

  int presentationMessageIndex(List<MessageEntity> messages, String key) {
    return messages.indexWhere((message) => cacheKey(message) == key);
  }

  bool mergeMessagesIntoPresentation(
    List<MessageEntity> presentationMessages,
    Iterable<MessageEntity> updates, {
    bool showUnknownMessages = true,
  }) {
    var changed = false;
    for (final message in updates) {
      final key = cacheKey(message);
      final index = presentationMessageIndex(presentationMessages, key);
      if (index >= 0) {
        if (presentationMessages[index] != message) {
          presentationMessages[index] = message;
          changed = true;
        }
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = message;
      } else if (showUnknownMessages) {
        presentationMessages.add(message);
        changed = true;
      }
    }
    return changed;
  }

  void storeMessage(MessageEntity message, {bool showIfUnknown = false}) {
    final key = cacheKey(message);
    final presentationMessages = cubit.state.messages.toList();
    final index = presentationMessageIndex(presentationMessages, key);
    if (index >= 0) {
      presentationMessages[index] = message;
      emitMessages(messages: presentationMessages);
      return;
    }
    if (paginationBuffer.containsKey(key)) {
      paginationBuffer[key] = message;
      return;
    }
    if (showIfUnknown) {
      presentationMessages.add(message);
      emitMessages(messages: presentationMessages);
    }
  }

  List<MessageEntity> sortMessages(Iterable<MessageEntity> messages) {
    final sorted = messages.toList();
    sorted.sort((a, b) {
      final timeCmp = displayOrder(a).compareTo(displayOrder(b));
      if (timeCmp != 0) return timeCmp;
      final senderCmp = a.senderId.compareTo(b.senderId);
      if (senderCmp != 0) return senderCmp;
      return a.id.compareTo(b.id);
    });
    return sorted;
  }

  List<MessageEntity> storeInitialMessagePages(
    Iterable<MessageEntity> messages,
  ) {
    final sorted = sortMessages(messages);
    final visibleStart = (sorted.length - ChatHandler.pageSize)
        .clamp(0, sorted.length)
        .toInt();
    final bufferStart = (visibleStart - ChatHandler.pageSize)
        .clamp(0, visibleStart)
        .toInt();

    paginationBuffer
      ..clear()
      ..addEntries(
        sorted
            .sublist(bufferStart, visibleStart)
            .map((message) => MapEntry(cacheKey(message), message)),
      );
    return sorted.sublist(visibleStart);
  }
}
