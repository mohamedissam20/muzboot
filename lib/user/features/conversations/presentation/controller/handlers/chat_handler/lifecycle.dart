part of '../chat_handler.dart';

// شرح: إلغاء رموز طلبات المحادثة وإعادة ضبط مؤشرات الاستدراك الجاري.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
extension CancelMessageWorkTokensPart on ChatHandler {
  void _cancelMessageWorkTokens() {
    completeInitialStartStreamReadiness();
    summaryCancelToken?.cancel();
    messageListenCancelToken?.cancel();
    ownStatusListenCancelToken?.cancel();
    loadCancelToken?.cancel();
    olderCancelToken?.cancel();
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    incomingCatchUpTarget = null;
    isCatchingUpIncoming = false;
    isInitialStartSyncing = false;
    final catchUpCompleter = incomingCatchUpCompleter;
    if (catchUpCompleter != null && !catchUpCompleter.isCompleted) {
      catchUpCompleter.complete();
    }
    incomingCatchUpCompleter = null;
  }
}

// شرح: إلغاء طلبات إيصالات القراءة والتسليم وتنظيف رموزها.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
extension CancelReceiptWorkPart on ChatHandler {
  void _cancelReceiptWork() {
    for (final token in receiptTokens.values) {
      token.cancel();
    }
    receiptTokens.clear();
  }
}

// شرح: إلغاء طلبات الإرسال ومؤقتات فشلها وتنظيف خرائط تتبعها.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
extension CancelSendWorkPart on ChatHandler {
  void _cancelSendWork() {
    for (final token in sendCancelTokens.values) {
      token.cancel();
    }
    sendCancelTokens.clear();
    for (final timer in sendFailureTimers.values) {
      timer.cancel();
    }
    sendFailureTimers.clear();
  }
}

// شرح: هذا الملف ينسق تنظيف العمل النشط عند إعادة تشغيل المحادثة أو إغلاقها.
// كل مجموعة موارد لها خطوة صغيرة مستقلة لتسهيل معرفة ما يتم إلغاؤه.
extension CancelActiveWorkPart on ChatHandler {
  Future<void> cancelActiveWork() async {
    await statusHandler.stop();
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    _cancelMessageWorkTokens();
    _cancelSendWork();
    _cancelReceiptWork();
    final oldMessageSubscription = messageSubscription;
    final oldStatusSubscription = ownStatusSubscription;
    messageSubscription = null;
    ownStatusSubscription = null;
    await oldMessageSubscription?.cancel();
    await oldStatusSubscription?.cancel();
  }
}

// شرح: هذا الملف مسؤول عن Dispose داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension DisposePart on ChatHandler {
  Future<void> dispose() async {
    startRequestId++;
    await connectivitySubscription?.cancel();
    connectivitySubscription = null;
    await cancelActiveWork();
  }
}

// شرح: هذا الملف مسؤول عن Other User Id Getter داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
extension OtherUserIdGetterPart on ChatHandler {
  Future<Either<Failure, String>> otherUserIdGetter({
    required String myId,
    required int currentRequestId,
    required CancelToken otherUserIdGetterCancelToken,
  }) async {
    final summaryResult = await getConversationSummaryUseCase.call(
      userId: myId,
      conversationId: cubit.conversationId,
      cancelToken: otherUserIdGetterCancelToken,
    );
    if (cubit.isClosed ||
        otherUserIdGetterCancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return Left(UnknownFailure(message: 'Failed to get other user ID'));
    }

    return summaryResult.fold(
      (failure) => Left(failure),
      (summary) => Right(summary.otherUserId),
    );
  }
}

// شرح: يرسل طلب تصفير عداد الرسائل غير المقروءة لهذه المحادثة عند فتحها.
// يحتفظ برمز الإلغاء كطلب الملخص، ويتوقف إذا أغلقت الشاشة أو أُلغي الطلب أو بدأت جلسة أحدث؛ وأخطاء الخادم تظهر كت toast كما سابقًا.
extension ClearStartUnreadCountPart on ChatHandler {
  Future<bool> _clearStartUnreadCount(String userId, int requestId) async {
    final token = CancelToken();
    summaryCancelToken = token;
    final result = await updateMessageReceiptUseCase
        .clearConversationUnreadCount(
          viewerId: userId,
          conversationId: cubit.conversationId,
          cancelToken: token,
        );
    if (!_isStartRequestCurrent(requestId, token)) return false;
    result.fold(
      (failure) => showToast(text: failure.message, state: ToastStates.error),
      (_) {},
    );
    return true;
  }
}

// يكمل إشارات أول لقطة للاستريمين كي يقدر start ينتظر المزامنة الأولية فقط.
extension CompleteStartStreamReadinessPart on ChatHandler {
  void completeInitialIncomingSnapshotReadiness(int requestId) {
    if (requestId != startRequestId) return;
    final completer = initialIncomingSnapshotReady;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void completeInitialOwnStatusSnapshotReadiness(int requestId) {
    if (requestId != startRequestId) return;
    final completer = initialOwnStatusSnapshotReady;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  void completeInitialStartStreamReadiness() {
    final incoming = initialIncomingSnapshotReady;
    if (incoming != null && !incoming.isCompleted) incoming.complete();
    final ownStatus = initialOwnStatusSnapshotReady;
    if (ownStatus != null && !ownStatus.isCompleted) ownStatus.complete();
    initialIncomingSnapshotReady = null;
    initialOwnStatusSnapshotReady = null;
  }
}

// شرح: يفتح استريم الرسائل الواردة ثم استريم حالات رسائل المستخدم بعد اكتمال التحميل الأولي.
// يفحص رقم الطلب بعد كل await حتى لا يفتح استريمًا تابعًا لجلسة لم تعد الحالية.
extension ConnectStartStreamsPart on ChatHandler {
  Future<void> _connectStartStreams(
    String userId,
    String partnerId,
    int requestId,
  ) async {
    await connectIncomingMessageStream(partnerId, requestId);
    if (!_isStartRequestCurrent(requestId)) return;
    await connectOwnMessageStatusStream(partnerId, userId, requestId);
  }
}

// شرح: ينشئ رمز إلغاء جديدًا لطلبات تحميل الرسائل الأولية ويحفظه في حالة ChatHandler.
// إرجاع الرمز نفسه يجعل كل الطلبات المتوازية قابلة للإلغاء معًا عند إغلاق الجلسة أو تبديلها.
extension CreateStartLoadTokenPart on ChatHandler {
  CancelToken _createStartLoadToken() {
    final token = CancelToken();
    loadCancelToken = token;
    return token;
  }
}

// شرح: ينظف الرسائل المعروضة ويضع حالة فشل واضحة عندما لا يوجد مستخدم مسجل الدخول.
// لا يبدأ أي طلب شبكة في هذه الحالة؛ ويعيد واجهة المحادثة إلى حالة disconnected كما كان السلوك الأصلي.
extension FailStartWithoutUserPart on ChatHandler {
  void _failStartWithoutUser() {
    paginationBuffer.clear();
    cubit.emit(
      cubit.state.copyWith(
        loadingState: const FailureLoading('User is not authenticated'),
        connectionStatus: ChatConnectionStatus.disconnected,
        messages: const [],
        isLoadingOlder: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        isPresenceStreamConnected: false,
        clearOtherUserLastSeenAt: true,
      ),
    );
  }
}

// شرح: يتحقق أن الـCubit ما زال مفتوحًا وأن الطلب الذي بدأ الجلسة هو الأحدث.
// عند تمرير رمز الإلغاء، يتحقق منه أيضًا حتى لا تكمل نتيجة تحميل قديم بعد بدء جلسة أحدث.
extension StartRequestGuardPart on ChatHandler {
  bool _isStartRequestCurrent(int requestId, [CancelToken? token]) =>
      !cubit.isClosed &&
      requestId == startRequestId &&
      !(token?.isCancelled ?? false);
}

// شرح: ينسق دمج الصفحتين الأوليتين بعد جلبهما، ويحدث المؤشرات وحالة الاتصال ثم يرسل التحديث للواجهة.
// تنفيذ الطلب المتوازي مفصول في ملف مستقل.
extension LoadInitialStartPagesPart on ChatHandler {
  Future<bool> _loadInitialStartPages(
    String userId,
    String partnerId,
    int requestId,
    CancelToken token,
  ) async {
    // getting my and his messages to merge
    final results = await _requestInitialStartPages(userId, partnerId, token);
    if (!_isStartRequestCurrent(requestId, token)) return false;

    final bool hasSuccessfulPage = results.any((result) => result.isRight());
    if (hasSuccessfulPage && !conversationClock.isSynchronized) {
      final Either<Failure, DateTime> clockResult = await conversationClock
          .synchronizeIfNeeded(userId: userId);
      if (!_isStartRequestCurrent(requestId, token)) return false;
      if (clockResult.isLeft()) {
        final Failure failure = clockResult.swap().getOrElse(
          () => throw StateError('Expected a conversation clock failure.'),
        );
        showToast(text: failure.message, state: ToastStates.error);
      }
    }

    String? failure;
    final candidates = cubit.state.messages.toList();
    final presentationUpdates = <MessageEntity>[];

    results[0].fold((value) => failure ??= value.message, (page) {
      mergePage(
        page,
        senderId: userId,
        candidates: candidates,
        presentationMessages: presentationUpdates,
      );
      ownCursor = page.nextCursor;
      hasMoreOwn = page.hasMore;
    });
    results[1].fold((value) => failure ??= value.message, (page) {
      mergePage(
        page,
        senderId: partnerId,
        candidates: candidates,
        presentationMessages: presentationUpdates,
      );
      incomingCursor = page.nextCursor;
      hasMoreIncoming = page.hasMore;
    });
    if (!_isStartRequestCurrent(requestId, token)) return false;

    candidates.addAll(presentationUpdates);
    final initialMessages = storeInitialMessagePages(candidates);

    // specifying the cursors from which we will start the new pagination
    incomingStreamCursor = latestIncomingSubmittedCursor(messages: candidates);

    initialPageFailureMessage = failure;

    emitMessages(
      messages: initialMessages,
      loadingState: Loading(),
      connectionStatus: ChatConnectionStatus.connecting,
    );
    return true;
  }
}

// شرح: تنفيذ طلبي أحدث الرسائل الصادرة والواردة بالتوازي.
// خطوة محددة من start، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
extension RequestInitialStartPagesPart on ChatHandler {
  Future<List<Either<Failure, ChatPage>>> _requestInitialStartPages(
    String userId,
    String partnerId,
    CancelToken token,
  ) => Future.wait([
    getOlderMessagesUseCase.call(
      messageOwnerId: partnerId,
      conversationId: cubit.conversationId,
      senderId: userId,
      orderBy: MessageModel.deliveredAtEndPoint,
      cancelToken: token,
    ),
    getOlderMessagesUseCase.call(
      messageOwnerId: userId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      orderBy: MessageModel.deliveredAtEndPoint,
      cancelToken: token,
    ),
  ]);
}

// شرح: يصفّر بيانات الجلسة السابقة قبل تحميل المحادثة من جديد.
// يفرغ الدفعة المخفية ومؤشرات الاستريم والـpagination والـcursors.
extension ResetStartStatePart on ChatHandler {
  void _resetStartState() {
    isInitialStartSyncing = false;
    initialPageFailureMessage = null;
    olderPageFailureMessage = null;
    paginationBuffer.clear();
    hasMoreOwn = false;
    hasMoreIncoming = false;
    isViewingLatest = true;
    ownCursor = null;
    incomingCursor = null;
    incomingStreamCursor = null;
    incomingCatchUpTarget = null;
  }
}

// شرح: يحدد معرف الطرف الآخر من المعرف المتوفر، أو يطلب ملخص المحادثة عند غيابه.
// إذا لم يمكن تحديده، يصدر فشلًا للواجهة ثم يعيد null لكي تتوقف بداية الجلسة بأمان.
extension ResolveStartPartnerPart on ChatHandler {
  Future<String?> _resolveStartPartner(String userId, int requestId) async {
    String? partnerId = cubit.otherUserId;
    String? failureMessage;
    final token = CancelToken();
    summaryCancelToken = token;
    if (partnerId?.isEmpty ?? true) {
      final result = await otherUserIdGetter(
        myId: userId,
        currentRequestId: requestId,
        otherUserIdGetterCancelToken: token,
      );
      result.fold(
        (failure) => failureMessage = failure.message,
        (value) => partnerId = value,
      );
    }
    if (partnerId?.isEmpty ?? true) {
      cubit.emit(
        cubit.state.copyWith(
          loadingState: FailureLoading(
            failureMessage ?? 'The other conversation member is missing.',
          ),
          connectionStatus: ChatConnectionStatus.disconnected,
        ),
      );
      return null;
    }
    return partnerId;
  }
}

// شرح: يحدّث حالة الواجهة لتعرض التحميل والاتصال الجاري، ويفرغ الرسائل القديمة ومؤشرات الحضور.
// يفصل تحديث العرض عن جلب البيانات كي يكون واضحًا متى تبدأ الواجهة جلسة جديدة.
extension ShowStartLoadingPart on ChatHandler {
  void _showStartLoading() {
    cubit.emit(
      cubit.state.copyWith(
        loadingState: Loading(),
        connectionStatus: ChatConnectionStatus.connecting,
        messages: const [],
        isPresenceStreamConnected: false,
        isOtherUserOnline: false,
        isOtherUserTyping: false,
        clearOtherUserLastSeenAt: true,
        isLoadingOlder: false,
      ),
    );
  }
}

// شرح: يبدأ مستمعي الحضور والكتابة للطرف الآخر بعد التأكد من معرفه.
// هذه الخطوة لا تنتظر شبكة الرسائل؛ فهي تفوض عملها إلى ChatStatusHandler كما كان من قبل.
extension StartPresenceAndTypingPart on ChatHandler {
  void _startPresenceAndTyping(String partnerId) {
    statusHandler.start(
      conversationId: cubit.conversationId,
      otherUserId: partnerId,
    );
  }
}

// خريطة بداية المحادثة — اقرأها من فوق لتحت:
//
// start()
//   ├─ يتأكد أن الـCubit مفتوح، ويعطي المحاولة رقمًا يميزها عن المحاولات القديمة.
//   ├─ يلغي شغل الجلسة السابقة، ثم يتأكد أن هذه ما زالت أحدث محاولة.
//   ├─ يتحقق من المستخدم، ويصفر البيانات القديمة ويعرض حالة التحميل.
//   ├─ يحدد الطرف الآخر، ثم يصفر عداد unread.
//   ├─ يبدأ استماع typing وpresence دون انتظار اكتمالهما.
//   ├─ يعيد الرسائل المعلقة المحفوظة محليًا.
//   ├─ يجلب صفحة من رسائلي وصفحة من رسائل الطرف الآخر بالتوازي، ثم يدمجهما.
//   └─ يفتح الاستريمين، ينتظر أول لقطة منهما وأي catch-up بدأ بعدها.
//
// الملفات المساعدة موجودة بجوار هذا الملف. هي أجزاء من ChatHandler نفسه
// (part/extensions)، لذلك تستخدم مخزنه ومؤشراته نفسها ولا تنشئ Handler جديدًا.
// هذه الدالة تنسق الترتيب فقط؛ تفاصيل كل خطوة موجودة في ملفها المساعد.
extension StartPart on ChatHandler {
  Future<void> start() async {
    // لا تبدأ شغلًا جديدًا بعد إغلاق الشاشة والـCubit.
    if (cubit.isClosed) return;

    // رقم جديد يبطل أي start أقدم ما زال ينتظر نتيجة async.
    final requestId = ++startRequestId;

    // انتظر إلغاء الاستريمات والطلبات والمؤقتات التي تخص تشغيلًا سابقًا.
    await cancelActiveWork();
    if (!_isStartRequestCurrent(requestId)) return;

    // لا يمكن جلب محادثة من دون حساب حالي.
    final userId = currentUserId;
    if (userId.isEmpty) {
      _failStartWithoutUser();
      return;
    }

    // امسح مخزن الجلسة السابقة، ثم اجعل الشاشة تعرض التحميل.
    _resetStartState();
    _showStartLoading();

    // استخدم معرف الطرف الآخر المعروف، أو استخرجه من ملخص المحادثة.
    final partnerId = await _resolveStartPartner(userId, requestId);
    if (partnerId == null) return;

    // خزّن الطرف الآخر واطلب تصفير عداد الرسائل غير المقروءة.
    cubit.emit(cubit.state.copyWith(otherUserId: partnerId));
    if (!await _clearStartUnreadCount(userId, requestId)) return;

    // يبدأ استماع typing وpresence في الخلفية؛ لا تنتظر وصول أول لقطة.
    _startPresenceAndTyping(partnerId);

    // رمز واحد لطلبي الصفحتين الأوليتين، كي يمكن إلغاؤهما معًا.
    final loadToken = _createStartLoadToken();

    // أعد الرسائل التي كانت محفوظة محليًا ولم يكتمل إرسالها.
    // فشل قراءتها يظهر Toast، لكنه لا يمنع تحميل الرسائل من الخادم.
    final pendingFailure = await loadPendingMessages();
    if (pendingFailure != null) {
      showToast(text: pendingFailure, state: ToastStates.error);
    }

    // لا تسمح لنتيجة تحميل قديم أن تكمل بعد إغلاق الجلسة أو استبدالها.
    if (!_isStartRequestCurrent(requestId, loadToken)) return;

    isInitialStartSyncing = true;

    // يجلب رسائلي ورسائل الطرف الآخر بالتوازي، يدمجهما في المخزن، ثم يحدث العرض.
    // إذا فشلت صفحة واحدة، تعرض حالة فشل جزئية لكن يظل فتح الاستريمات ممكنًا.
    if (!await _loadInitialStartPages(
      userId,
      partnerId,
      requestId,
      loadToken,
    )) {
      return;
    }

    // لا ننهي التحميل الأولي قبل وصول أول لقطة من استريمي الرسائل.
    final incomingReady = Completer<void>();
    final ownStatusReady = Completer<void>();
    initialIncomingSnapshotReady = incomingReady;
    initialOwnStatusSnapshotReady = ownStatusReady;

    // افتح استريم الرسائل الواردة أولًا، ثم استريم حالات رسائلي.
    await _connectStartStreams(userId, partnerId, requestId);
    if (!_isStartRequestCurrent(requestId, loadToken)) return;

    await Future.wait([incomingReady.future, ownStatusReady.future]);
    if (!_isStartRequestCurrent(requestId, loadToken)) return;

    // انتظر استدراك الرسائل التي وصلت مع أول لقطات الاستريم قبل إخفاء التحميل.
    await waitForIncomingCatchUpToSettle();
    if (!_isStartRequestCurrent(requestId, loadToken)) return;

    initialIncomingSnapshotReady = null;
    initialOwnStatusSnapshotReady = null;
    isInitialStartSyncing = false;
    emitMessages(
      loadingState: initialPageFailureMessage == null
          ? SuccessfulLoading()
          : FailureLoading(initialPageFailureMessage!),
    );
  }
}
