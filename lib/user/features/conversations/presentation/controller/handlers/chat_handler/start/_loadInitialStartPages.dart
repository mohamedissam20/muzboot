// شرح: ينسق دمج الصفحتين الأوليتين بعد جلبهما، ويحدث المؤشرات وحالة الاتصال ثم يرسل التحديث للواجهة.
// تنفيذ الطلب المتوازي مفصول في ملف مستقل.
part of '../../chat_handler.dart';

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
