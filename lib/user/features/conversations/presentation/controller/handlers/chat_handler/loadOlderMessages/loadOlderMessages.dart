// شرح: هذا الملف ينسق طلب الصفحة الأقدم. يحسب ما هو مخفي، ويطلب فقط العدد الناقص لكل مرسل، ثم يدمج النتيجة ويحدّث العرض.
// تفاصيل الحساب والتحميل والدمج موجودة في ملفات صغيرة بجوار هذا الملف.
part of '../../chat_handler.dart';

extension LoadOlderMessagesPart on ChatHandler {
  Future<void> loadOlderMessages() async {
    final messages = sortedLoadedMessages();
    final hiddenCount = (messages.length - visibleCount)
        .clamp(0, messages.length)
        .toInt();
    if (cubit.isClosed ||
        cubit.state.isLoadingOlder ||
        (hiddenCount == 0 && !hasMoreOwn && !hasMoreIncoming))
      return;
    final userId = currentUserId;
    final partnerId = otherUserId;
    if (userId.isEmpty || partnerId == null || partnerId.isEmpty) return;
    final pageSizes = _getOlderPageSizes(
      messages,
      hiddenCount,
      userId,
      partnerId,
    );
    final ownPageSize = pageSizes['own']!;
    final incomingPageSize = pageSizes['incoming']!;
    cubit.emit(cubit.state.copyWith(isLoadingOlder: true));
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
    if (results == null || cubit.isClosed || token.isCancelled) return;
    failureMessage = _mergeOlderMessageResults(
      results,
      userId,
      partnerId,
      failureMessage,
    );
    if (cubit.isClosed || token.isCancelled) return;
    _finishOlderPageLoad(failureMessage);
  }
}
