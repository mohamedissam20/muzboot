// شرح: هذا الملف مسؤول عن Update Incoming Receipt داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension UpdateIncomingReceiptPart on ChatHandler {
  void updateIncomingReceipt(MessageEntity message) {
    if (message.senderId == currentUserId) return;
    if (isViewingLatest && !message.isSeen) {
      markReceipt(message: message, markSeen: true);
    } else if (message.deliveredAt == null) {
      markReceipt(message: message, markSeen: false);
    }
  }
}
