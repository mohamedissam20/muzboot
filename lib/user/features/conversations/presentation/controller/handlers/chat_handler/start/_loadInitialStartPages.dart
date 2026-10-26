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
    final results = await _requestInitialStartPages(userId, partnerId, token);
    if (!_isStartRequestCurrent(requestId, token)) return false;
    String? failure;
    results[0].fold((value) => failure ??= value.message, (page) {
      mergePage(page, senderId: userId);
      ownCursor = page.nextCursor;
      hasMoreOwn = page.hasMore;
    });
    results[1].fold((value) => failure ??= value.message, (page) {
      mergePage(page, senderId: partnerId);
      incomingCursor = page.nextCursor;
      hasMoreIncoming = page.hasMore;
    });
    if (!_isStartRequestCurrent(requestId, token)) return false;
    incomingStreamCursor = latestIncomingSubmittedCursor();
    emitMessages(
      loadingState: failure == null
          ? SuccessfulLoading()
          : FailureLoading(failure!),
      connectionStatus: failure == null
          ? ChatConnectionStatus.connected
          : ChatConnectionStatus.disconnected,
    );
    return true;
  }
}
