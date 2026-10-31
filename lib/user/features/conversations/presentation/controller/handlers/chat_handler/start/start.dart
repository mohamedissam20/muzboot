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
part of '../../chat_handler.dart';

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
