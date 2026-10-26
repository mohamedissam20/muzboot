// شرح: هذا الملف مسؤول عن Latest Submitted Cursor داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension LatestSubmittedCursorPart on ChatHandler {
  ChatPaginationCursor? latestSubmittedCursor(
    Iterable<MessageEntity> messages,
  ) {
    ChatPaginationCursor? latest;
    for (final msg in messages) {
      final cursor = ChatPaginationCursor(
        timestamp: msg.submittedAt.millisecondsSinceEpoch,
        key: msg.id,
      );
      if (latest == null || compareCursors(cursor, latest) > 0) {
        latest = cursor;
      }
    }
    return latest;
  }
}
