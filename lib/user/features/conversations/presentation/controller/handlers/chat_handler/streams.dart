part of '../chat_handler.dart';

// شرح: إلغاء اشتراك الرسائل الواردة ورمزه السابقين قبل فتح استريم جديد.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
extension CancelPreviousIncomingStreamPart on ChatHandler {
  Future<void> _cancelPreviousIncomingStream() async {
    final token = messageListenCancelToken;
    final subscription = messageSubscription;
    messageListenCancelToken = null;
    messageSubscription = null;
    token?.cancel('Replacing incoming message stream');
    await subscription?.cancel();
  }
}

// شرح: عرض خطأ الاستريم وتحديث حالة الاتصال دون إزالة الرسائل المحملة.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
extension EmitIncomingStreamFailurePart on ChatHandler {
  void _emitIncomingStreamFailure(Failure failure) {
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

// شرح: ربط أحداث الاستريم بالمعالج، مع تجاهل الأحداث القديمة أو الملغاة ومعالجة أخطاء البث.
// هذه وظيفة صغيرة من فتح استريم الرسائل الواردة، وتستخدم حالة ChatHandler نفسها.
extension ListenToIncomingSnapshotsPart on ChatHandler {
  void _listenToIncomingSnapshots(
    Stream<Either<Failure, Map<String, dynamic>>> stream,
    CancelToken token,
    int requestId,
  ) {
    messageSubscription = stream.listen(
      (result) {
        if (cubit.isClosed ||
            token.isCancelled ||
            requestId != startRequestId) {
          return;
        }
        result.fold(_emitIncomingStreamFailure, handleIncomingSnapshot);
        completeInitialIncomingSnapshotReadiness(requestId);
      },
      onError: (Object error, StackTrace stackTrace) {
        if (cubit.isClosed ||
            token.isCancelled ||
            requestId != startRequestId) {
          return;
        }
        _emitIncomingStreamFailure(FailureMapper.fromObject(error, stackTrace));
        completeInitialIncomingSnapshotReadiness(requestId);
      },
    );
  }
}

// شرح: هذا الملف يفتح استريم الرسائل الواردة للطرف الآخر. يلغي الاشتراك السابق، يطلب استريمًا جديدًا، ويتحقق من رقم الجلسة بعد كل انتظار.
// تفاصيل الإلغاء ومعالجة أحداث الاستريم والأخطاء موجودة في ملفات صغيرة بجواره.
extension ConnectIncomingMessageStreamPart on ChatHandler {
  Future<void> connectIncomingMessageStream(
    String partnerId,
    int requestId,
  ) async {
    await _cancelPreviousIncomingStream();
    if (cubit.isClosed || requestId != startRequestId) return;
    final token = CancelToken();
    messageListenCancelToken = token;
    final result = await listenMessagesUseCase.call(
      viewerId: currentUserId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      cancelToken: token,
    );
    if (cubit.isClosed || token.isCancelled || requestId != startRequestId) {
      return;
    }
    result.fold((failure) {
      _emitIncomingStreamFailure(failure);
      completeInitialIncomingSnapshotReadiness(requestId);
    }, (stream) => _listenToIncomingSnapshots(stream, token, requestId));
  }
}

// شرح: هذا الملف مسؤول عن Connect Own Message Status Stream داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension ConnectOwnMessageStatusStreamPart on ChatHandler {
  Future<void> connectOwnMessageStatusStream(
    String messageOwnerId,
    String senderId,
    int currentRequestId,
  ) async {
    ownStatusListenCancelToken?.cancel();
    await ownStatusSubscription?.cancel();
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final cancelToken = CancelToken();
    ownStatusListenCancelToken = cancelToken;
    final result = await listenMessagesUseCase.call(
      viewerId: messageOwnerId,
      conversationId: cubit.conversationId,
      senderId: senderId,
      cancelToken: cancelToken,
    );
    if (cubit.isClosed ||
        cancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    result.fold(
      (_) {
        completeInitialOwnStatusSnapshotReadiness(currentRequestId);
      },
      (stream) {
        ownStatusSubscription = stream.listen(
          (snapshotResult) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            snapshotResult.fold((_) {}, handleOwnMessageStatusSnapshot);
            completeInitialOwnStatusSnapshotReadiness(currentRequestId);
          },
          onError: (_) {
            completeInitialOwnStatusSnapshotReadiness(currentRequestId);
          },
        );
      },
    );
  }
}

// شرح: تحويل سجل واحد من snapshot إلى رسالة، ودمجها مع النسخة المحلية، وإبقاء الرسائل غير المستلمة خارج العرض.
// هذه خطوة مستقلة من handleIncomingSnapshot، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
extension MergeIncomingSnapshotEntryPart on ChatHandler {
  void _mergeIncomingSnapshotEntry(
    String id,
    dynamic rawValue,
    String partnerId,
    List<MessageEntity> presentationMessages,
    List<MessageEntity> receivedMessages,
    List<MessageEntity> initialUnknownMessages,
  ) {
    if (rawValue is! Map) return;
    try {
      final data = Map<String, dynamic>.from(rawValue)
        ..[MessageModel.idEndPoint] = id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => partnerId);
      final message = MessageModel.fromJson(data);
      final key = cacheKey(message);
      final presentationIndex = presentationMessageIndex(
        presentationMessages,
        key,
      );
      final previous = presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key];
      final merged = mergeMessage(message, previous);
      if (merged.deliveredAt == null) {
        updateIncomingReceipt(merged);
        return;
      }
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = merged;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = merged;
      } else if (incomingStreamCursor == null) {
        initialUnknownMessages.add(merged);
      } else {
        final messageCursor = latestSubmittedCursor([merged]);
        if (messageCursor == null ||
            compareCursors(messageCursor, incomingStreamCursor!) <= 0) {
          return;
        }
        presentationMessages.add(merged);
      }
      receivedMessages.add(merged);
    } catch (_) {
      return;
    }
  }
}

// شرح: ترتيب الرسائل الصالحة حسب وقت الإرسال ثم تحديث إيصالاتها.
// هذه خطوة مستقلة من handleIncomingSnapshot، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
extension SortAndMarkIncomingSnapshotPart on ChatHandler {
  void _sortAndMarkIncomingSnapshot(List<MessageEntity> messages) {
    messages.sort((a, b) {
      final result = a.submittedAt.compareTo(b.submittedAt);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
    for (final message in messages) {
      updateIncomingReceipt(message);
    }
  }
}

// شرح: هذا الملف يعالج snapshot كاملًا من استريم الرسائل الواردة. يجمع السجلات الصالحة، يحسب الرسائل الجديدة، ويحدث المؤشر والواجهة.
// قراءة سجل واحد وترتيب الإيصالات لهما ملفات مستقلة في المجلد نفسه.
extension HandleIncomingSnapshotPart on ChatHandler {
  void handleIncomingSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    final partnerId = otherUserId;
    if (partnerId == null || partnerId.isEmpty) return;
    final presentationMessages = cubit.state.messages.toList();
    final knownMessageKeys = <String>{
      ...presentationMessages.map(cacheKey),
      ...paginationBuffer.keys,
    };
    final receivedMessages = <MessageEntity>[];
    final initialUnknownMessages = <MessageEntity>[];
    for (final entry in snapshot.entries) {
      _mergeIncomingSnapshotEntry(
        entry.key,
        entry.value,
        partnerId,
        presentationMessages,
        receivedMessages,
        initialUnknownMessages,
      );
    }
    _sortAndMarkIncomingSnapshot(receivedMessages);
    List<MessageEntity>? initialMessages;
    if (incomingStreamCursor == null && initialUnknownMessages.isNotEmpty) {
      initialMessages = storeInitialMessagePages([
        ...presentationMessages,
        ...paginationBuffer.values,
        ...initialUnknownMessages,
      ]);
    }
    final latestCursor = latestSubmittedCursor(receivedMessages);
    final receivedNewMessage = receivedMessages.any(
      (message) => !knownMessageKeys.contains(cacheKey(message)),
    );
    if (receivedNewMessage &&
        !isInitialStartSyncing &&
        initialIncomingSnapshotReady == null) {
      statusHandler.onIncomingMessageReceived();
    }
    if (incomingStreamCursor == null && latestCursor != null) {
      incomingStreamCursor = latestCursor;
    } else if (latestCursor != null) {
      queueIncomingCatchUp(latestCursor);
    }
    emitMessages(
      messages: initialMessages ?? presentationMessages,
      loadingState: SuccessfulLoading(),
      connectionStatus: ChatConnectionStatus.connected,
    );
  }
}

// شرح: معالجة سجل واحد من تحديث حالة رسائل المستخدم، ودمجه وإلغاء مؤقته عند تأكيد الإرسال.
// خطوة صغيرة منفصلة ضمن handleOwnMessageStatusSnapshot، وتستعمل بيانات ChatHandler الحالية كما هي.
extension MergeOwnMessageStatusEntryPart on ChatHandler {
  bool _mergeOwnMessageStatusEntry(
    MapEntry<String, dynamic> entry,
    List<String> confirmedIds,
    List<MessageEntity> presentationMessages,
    int? latestKnownOwnTimestamp,
  ) {
    if (entry.value is! Map) return false;
    try {
      final data = Map<String, dynamic>.from(entry.value as Map)
        ..[MessageModel.idEndPoint] = entry.key
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => currentUserId);
      final server = MessageModel.fromJson(data);
      final key = cacheKey(server);
      confirmedIds.add(server.id);
      final presentationIndex = presentationMessageIndex(
        presentationMessages,
        key,
      );
      final current = presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key];
      if (current == null &&
          (latestKnownOwnTimestamp == null ||
              server.createdAt.millisecondsSinceEpoch <=
                  latestKnownOwnTimestamp)) {
        return false;
      }
      final merged = mergeMessage(server, current);
      final awaiting = current?.isPending == true || current?.isFailed == true;
      if (current != null &&
          merged.deliveredAt == current.deliveredAt &&
          merged.isSeen == current.isSeen &&
          !awaiting) {
        return false;
      }
      final confirmed = merged.copyWith(isPending: false, isFailed: false);
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = confirmed;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = confirmed;
      } else {
        presentationMessages.add(confirmed);
      }
      sendFailureTimers.remove(key)?.cancel();
      sendCancelTokens.remove(key)?.cancel();
      return true;
    } catch (_) {
      return false;
    }
  }
}

// شرح: هذا الملف يعالج snapshot لحالات رسائل المستخدم، ويجمع معرّفات الرسائل المؤكدة ثم يصدر تحديثًا واحدًا للواجهة.
// دمج كل سجل مفصول في ملف مجاور لتبقى هذه الميثود قصيرة.
extension HandleOwnMessageStatusSnapshotPart on ChatHandler {
  void handleOwnMessageStatusSnapshot(Map<String, dynamic> snapshot) {
    if (cubit.isClosed) return;
    var hasUpdates = false;
    final confirmedIds = <String>[];
    final presentationMessages = cubit.state.messages.toList();
    final latestKnownOwnTimestamp = retainedMessages
        .where((message) => message.senderId == currentUserId)
        .map((message) => message.createdAt.millisecondsSinceEpoch)
        .fold<int?>(null, (latest, timestamp) {
          return latest == null || timestamp > latest ? timestamp : latest;
        });
    for (final entry in snapshot.entries) {
      if (_mergeOwnMessageStatusEntry(
        entry,
        confirmedIds,
        presentationMessages,
        latestKnownOwnTimestamp,
      )) {
        hasUpdates = true;
      }
    }
    discardPendingMessages(confirmedIds);
    if (hasUpdates) {
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
      );
    }
  }
}
