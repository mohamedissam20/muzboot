// شرح: هذا الملف ينسق طلب الصفحة الأقدم. يكمل الـbuffer إلى 50 رسالة، ثم يعرضها.
// تفاصيل الحساب والتحميل والدمج موجودة في ملفات صغيرة بجوار هذا الملف.
part of '../../chat_handler.dart';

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
