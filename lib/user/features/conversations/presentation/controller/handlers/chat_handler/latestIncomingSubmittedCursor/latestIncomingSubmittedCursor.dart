// شرح: هذا الملف مسؤول عن Latest Incoming Submitted Cursor داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension LatestIncomingSubmittedCursorPart on ChatHandler {
  ChatPaginationCursor? latestIncomingSubmittedCursor({
    Iterable<MessageEntity>? messages,
  }) {
    final incomingMessages = (messages ?? retainedMessages)
        .where((msg) => msg.senderId != currentUserId)
        .toList(growable: false);
    return latestSubmittedCursor(incomingMessages);
  }
}
