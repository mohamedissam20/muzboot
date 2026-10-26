// شرح: هذا الملف مسؤول عن Compare Cursors داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension CompareCursorsPart on ChatHandler {
  int compareCursors(ChatPaginationCursor a, ChatPaginationCursor b) {
    final cmp = a.timestamp.compareTo(b.timestamp);
    return cmp != 0 ? cmp : a.key.compareTo(b.key);
  }
}
