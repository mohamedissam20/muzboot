// شرح: هذا الملف مسؤول عن Sorted Loaded Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension SortedLoadedMessagesPart on ChatHandler {
  List<MessageEntity> sortedLoadedMessages() {
    final messages = loadedMessages.values.toList();
    messages.sort((a, b) {
      final timeCmp = displayOrder(a).compareTo(displayOrder(b));
      if (timeCmp != 0) return timeCmp;
      final senderCmp = a.senderId.compareTo(b.senderId);
      if (senderCmp != 0) return senderCmp;
      return a.id.compareTo(b.id);
    });
    return messages;
  }
}
