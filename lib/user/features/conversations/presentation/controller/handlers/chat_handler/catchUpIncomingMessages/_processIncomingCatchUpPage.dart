// شرح: دمج صفحة الاستدراك وتحديث المؤشر، ثم تحديد ما إذا كان الاستدراك اكتمل أو يحتاج صفحة أخرى.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
part of '../../chat_handler.dart';

extension ProcessIncomingCatchUpPagePart on ChatHandler {
  bool _processIncomingCatchUpPage(
    ChatPage page,
    ChatPaginationCursor cursor,
    ChatPaginationCursor target,
    String partnerId,
  ) {
    final presentationMessages = cubit.state.messages.toList();
    final addedCount = mergePage(
      page,
      senderId: partnerId,
      candidates: <MessageEntity>[],
      presentationMessages: presentationMessages,
      showNewMessagesInPresentation: true,
    );
    if (addedCount > 0 &&
        !isInitialStartSyncing &&
        initialIncomingSnapshotReady == null) {
      statusHandler.onIncomingMessageReceived();
    }
    if (page.nextCursor == null ||
        compareCursors(page.nextCursor!, cursor) <= 0) {
      incomingStreamCursor = target;
      incomingCatchUpTarget = null;
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
      return true;
    }
    incomingStreamCursor = page.nextCursor;
    if (addedCount > 0 || page.items.isNotEmpty) {
      emitMessages(
        messages: presentationMessages,
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
    }
    if (!page.hasMore) {
      final latestTarget = incomingCatchUpTarget;
      if (latestTarget == null ||
          compareCursors(latestTarget, incomingStreamCursor!) <= 0) {
        incomingCatchUpTarget = null;
        return true;
      }
    }
    return false;
  }
}
