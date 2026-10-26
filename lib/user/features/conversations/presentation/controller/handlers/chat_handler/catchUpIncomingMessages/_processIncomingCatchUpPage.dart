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
    final addedCount = mergePage(
      page,
      senderId: partnerId,
      countAsLive: countIncomingCatchUpAsLive,
    );
    if (page.nextCursor == null ||
        compareCursors(page.nextCursor!, cursor) <= 0) {
      incomingStreamCursor = target;
      incomingCatchUpTarget = null;
      countIncomingCatchUpAsLive = false;
      emitMessages(
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
      return true;
    }
    incomingStreamCursor = page.nextCursor;
    if (addedCount > 0)
      emitMessages(
        loadingState: SuccessfulLoading(),
        connectionStatus: ChatConnectionStatus.connected,
      );
    if (!page.hasMore) {
      final latestTarget = incomingCatchUpTarget;
      if (latestTarget == null ||
          compareCursors(latestTarget, incomingStreamCursor!) <= 0) {
        incomingCatchUpTarget = null;
        countIncomingCatchUpAsLive = false;
        return true;
      }
    }
    return false;
  }
}
