part of '../chat_handler.dart';

// شرح: حساب عدد الرسائل المخفية حاليًا لكل مرسل لاستخدامه عند تحديد حجم الصفحة التالية.
// هذه خطوة مستقلة من تحميل الصفحة القديمة، وتستخدم نفس حالة ChatHandler دون تغيير الواجهة أو ترتيب التنفيذ.
extension CountHiddenMessagesBySenderPart on ChatHandler {
  Map<String, int> _countHiddenMessagesBySender(List<MessageEntity> messages) {
    final counts = <String, int>{};
    for (final message in messages) {
      counts.update(message.senderId, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}

// شرح: طلب الصفحة القديمة الخاصة برسائل الطرف الآخر فقط إذا كان هناك المزيد وما زال حجم الطلب موجبًا.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
extension FetchOlderIncomingPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>?> _fetchOlderIncomingPage(
    String userId,
    String partnerId,
    int pageSize,
    CancelToken token,
  ) {
    if (!hasMoreIncoming || incomingCursor == null || pageSize == 0) {
      return Future.value(null);
    }
    return getOlderMessagesUseCase.call(
      messageOwnerId: userId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      orderBy: MessageModel.deliveredAtEndPoint,
      cursor: incomingCursor,
      pageSize: pageSize,
      cancelToken: token,
    );
  }
}

// شرح: يجمع طلبي الرسائل القديمة بالتوازي، ويحول الاستثناء إلى حالة فشل للواجهة وتنبيه.
// بناء كل طلب موجود في ملف مستقل داخل هذا المجلد.
extension FetchOlderMessagePagesPart on ChatHandler {
  Future<List<Either<Failure, ChatPage>?>?> _fetchOlderMessagePages({
    required String userId,
    required String partnerId,
    required int ownPageSize,
    required int incomingPageSize,
    required CancelToken token,
  }) async {
    try {
      return await Future.wait([
        _fetchOlderOwnPage(userId, partnerId, ownPageSize, token),
        _fetchOlderIncomingPage(userId, partnerId, incomingPageSize, token),
      ]);
    } catch (error, stackTrace) {
      if (cubit.isClosed || token.isCancelled) return null;
      final message = FailureMapper.fromObject(error, stackTrace).message;
      olderPageFailureMessage = message;
      showToast(text: message, state: ToastStates.error);
      return null;
    }
  }
}

// شرح: طلب الصفحة القديمة الخاصة برسائل المستخدم فقط إذا كان هناك المزيد وما زال حجم الطلب موجبًا.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
extension FetchOlderOwnPagePart on ChatHandler {
  Future<Either<Failure, ChatPage>?> _fetchOlderOwnPage(
    String userId,
    String partnerId,
    int pageSize,
    CancelToken token,
  ) {
    if (!hasMoreOwn || ownCursor == null || pageSize == 0) {
      return Future.value(null);
    }
    return getOlderMessagesUseCase.call(
      messageOwnerId: partnerId,
      conversationId: cubit.conversationId,
      senderId: userId,
      orderBy: MessageModel.createdAtEndPoint,
      cursor: ownCursor,
      pageSize: pageSize,
      cancelToken: token,
    );
  }
}

// شرح: يضيف أقدم 50 مرشحة لقائمة العرض، ويحتفظ بالـ50 السابقة لها للطلب القادم.
// وظيفة فرعية صغيرة من loadOlderMessages لتسهيل متابعة التنفيذ.
extension FinishOlderPageLoadPart on ChatHandler {
  void _finishOlderPageLoad(
    String? failureMessage, {
    required bool revealCachedMessages,
    required bool pageLoaded,
    required List<MessageEntity> candidates,
    required List<MessageEntity> presentationUpdates,
  }) {
    if (pageLoaded || revealCachedMessages) {
      final sortedCandidates = sortMessages(candidates);
      final promoteStart = (sortedCandidates.length - ChatHandler.pageSize)
          .clamp(0, sortedCandidates.length)
          .toInt();
      final bufferStart = (promoteStart - ChatHandler.pageSize)
          .clamp(0, promoteStart)
          .toInt();
      final nextPresentation = cubit.state.messages.toList();
      mergeMessagesIntoPresentation(
        nextPresentation,
        presentationUpdates,
        showUnknownMessages: false,
      );
      for (final message in sortedCandidates.skip(promoteStart)) {
        final key = cacheKey(message);
        if (presentationMessageIndex(nextPresentation, key) < 0) {
          nextPresentation.add(message);
        }
      }
      paginationBuffer
        ..clear()
        ..addEntries(
          sortedCandidates
              .sublist(bufferStart, promoteStart)
              .map((message) => MapEntry(cacheKey(message), message)),
        );
      emitMessages(
        messages: nextPresentation,
        isLoadingOlder: true,
        loadingState: failureMessage == null
            ? null
            : FailureLoading(failureMessage),
      );
    } else {
      emitMessages(
        isLoadingOlder: true,
        loadingState: failureMessage == null
            ? null
            : FailureLoading(failureMessage),
      );
    }
    if (failureMessage != null) {
      showToast(text: failureMessage, state: ToastStates.error);
    }
  }
}

// شرح: تحويل عدد الرسائل المخفية لكل مرسل إلى أحجام الطلبين القادمين.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
extension GetOlderPageSizesPart on ChatHandler {
  Map<String, int> _getOlderPageSizes(
    List<MessageEntity> bufferedMessages,
    String userId,
    String partnerId,
  ) {
    final bufferedBySender = _countHiddenMessagesBySender(bufferedMessages);
    return {
      'own': (ChatHandler.pageSize - (bufferedBySender[userId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
      'incoming': (ChatHandler.pageSize - (bufferedBySender[partnerId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
    };
  }
}

// شرح: دمج نتيجة صفحة كل مرسل وتحديث المؤشر وعلامة وجود صفحات أخرى، مع الاحتفاظ بأول رسالة فشل.
// هذه خطوة مستقلة من تحميل الصفحة القديمة، وتستخدم نفس حالة ChatHandler دون تغيير الواجهة أو ترتيب التنفيذ.
extension MergeOlderMessageResultsPart on ChatHandler {
  String? _mergeOlderMessageResults(
    List<Either<Failure, ChatPage>?> results,
    String userId,
    String partnerId,
    String? initialFailure,
    List<MessageEntity> candidates,
    List<MessageEntity> presentationUpdates,
  ) {
    String? failureMessage = initialFailure;
    final ownResult = results[0];
    if (ownResult != null) {
      ownResult.fold((failure) => failureMessage = failure.message, (page) {
        mergePage(
          page,
          senderId: userId,
          candidates: candidates,
          presentationMessages: presentationUpdates,
        );
        ownCursor = page.nextCursor;
        hasMoreOwn = page.hasMore;
      });
    }
    final incomingResult = results[1];
    if (incomingResult != null) {
      incomingResult.fold((failure) => failureMessage ??= failure.message, (
        page,
      ) {
        mergePage(
          page,
          senderId: partnerId,
          candidates: candidates,
          presentationMessages: presentationUpdates,
        );
        incomingCursor = page.nextCursor;
        hasMoreIncoming = page.hasMore;
      });
    }
    return failureMessage;
  }
}

// شرح: هذا الملف ينسق طلب الصفحة الأقدم. يكمل الـbuffer إلى 50 رسالة، ثم يعرضها.
// تفاصيل الحساب والتحميل والدمج موجودة في ملفات صغيرة بجوار هذا الملف.
extension LoadOlderMessagesPart on ChatHandler {
  Future<void> loadOlderMessages() async {
    if (cubit.isClosed ||
        cubit.state.isLoadingOlder ||
        (paginationBuffer.isEmpty && !hasMoreOwn && !hasMoreIncoming)) {
      return;
    }
    final userId = currentUserId;
    final partnerId = otherUserId;
    if (userId.isEmpty || partnerId == null || partnerId.isEmpty) return;
    final pageSizes = _getOlderPageSizes(
      paginationBuffer.values.toList(growable: false),
      userId,
      partnerId,
    );
    final ownPageSize = pageSizes['own']!;
    final incomingPageSize = pageSizes['incoming']!;
    cubit.emit(cubit.state.copyWith(isLoadingOlder: true));
    olderPageFailureMessage = null;
    olderCancelToken?.cancel();
    final token = CancelToken();
    olderCancelToken = token;
    var failureMessage = await loadPendingMessages();
    if (cubit.isClosed || token.isCancelled) return;
    final results = await _fetchOlderMessagePages(
      userId: userId,
      partnerId: partnerId,
      ownPageSize: ownPageSize,
      incomingPageSize: incomingPageSize,
      token: token,
    );

    if (cubit.isClosed || token.isCancelled) return;

    // انتظر أي catch-up نشط أو هدف وصل من الاستريم أثناء طلب الصفحة.
    while (true) {
      final catchUpSettled = await waitForIncomingCatchUpToSettle();
      if (!catchUpSettled || !hasPendingIncomingCatchUp) break;
    }
    if (cubit.isClosed || token.isCancelled) return;

    if (results == null) {
      emitMessages(
        isLoadingOlder: false,
        loadingState: FailureLoading(
          olderPageFailureMessage ?? 'Could not load older messages.',
        ),
      );
      return;
    }

    final hasSuccessfulPage = results.any(
      (result) => result?.isRight() ?? false,
    );
    final noRemoteRequest = results.every((result) => result == null);
    final candidates = paginationBuffer.values.toList();
    final presentationUpdates = cubit.state.messages.toList();
    failureMessage = _mergeOlderMessageResults(
      results,
      userId,
      partnerId,
      failureMessage,
      candidates,
      presentationUpdates,
    );
    if (cubit.isClosed || token.isCancelled) return;
    _finishOlderPageLoad(
      failureMessage,
      revealCachedMessages: noRemoteRequest && candidates.isNotEmpty,
      pageLoaded: hasSuccessfulPage,
      candidates: candidates,
      presentationUpdates: presentationUpdates,
    );

    // انتظر أي catch-up وصل أثناء دمج الصفحة قبل إخفاء مؤشر التحميل.
    while (hasPendingIncomingCatchUp) {
      final catchUpSettled = await waitForIncomingCatchUpToSettle();
      if (!catchUpSettled) break;
    }

    emitMessages(isLoadingOlder: false);
  }
}

// شرح: هذا الملف مسؤول عن Load Pending Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension LoadPendingMessagesPart on ChatHandler {
  Future<String?> loadPendingMessages({int? createdAtInclusive}) async {
    try {
      final pendingMessages = await pendingMessagesLocalDataSource.getAfter(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        createdAtInclusive: createdAtInclusive,
      );
      final confirmedIds = <String>[];
      final presentationMessages = cubit.state.messages.toList();
      var presentationChanged = false;

      for (final localMessage in pendingMessages) {
        final message = localMessage.message;
        final key = cacheKey(message);
        final currentMessage = findStoredMessage(
          key,
          presentationMessages: presentationMessages,
        );

        // The page or live status stream already confirmed this message.
        if (currentMessage != null &&
            !currentMessage.isPending &&
            !currentMessage.isFailed) {
          confirmedIds.add(message.id);
          continue;
        }
        // Do not turn an active send in this chat into a retryable failure.
        if (currentMessage?.isPending == true) continue;

        final presentationIndex = presentationMessageIndex(
          presentationMessages,
          key,
        );
        if (presentationIndex >= 0) {
          presentationMessages[presentationIndex] = message;
          presentationChanged = true;
        } else if (paginationBuffer.containsKey(key)) {
          paginationBuffer[key] = message;
        } else {
          presentationMessages.add(message);
          presentationChanged = true;
        }
      }

      await pendingMessagesLocalDataSource.deleteMany(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        messageIds: confirmedIds,
      );
      if (presentationChanged) {
        emitMessages(messages: presentationMessages);
      }
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }
}
