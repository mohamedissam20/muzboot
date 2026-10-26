// شرح: هذا الملف مسؤول عن Queue Incoming Catch Up داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension QueueIncomingCatchUpPart on ChatHandler {
  void queueIncomingCatchUp(
    ChatPaginationCursor target, {
    required bool countAsLive,
  }) {
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    final current = incomingCatchUpTarget;
    if (current == null || compareCursors(target, current) > 0) {
      incomingCatchUpTarget = target;
    }
    countIncomingCatchUpAsLive |= countAsLive;
    if (!isCatchingUpIncoming) {
      unawaited(catchUpIncomingMessages());
    }
  }
}
