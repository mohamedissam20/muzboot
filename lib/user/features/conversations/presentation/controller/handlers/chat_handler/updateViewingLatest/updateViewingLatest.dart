// شرح: هذا الملف مسؤول عن Update Viewing Latest داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension UpdateViewingLatestPart on ChatHandler {
  void updateViewingLatest(bool isViewingLatestValue) {
    if (cubit.isClosed || isViewingLatest == isViewingLatestValue) return;
    isViewingLatest = isViewingLatestValue;
    if (!isViewingLatestValue) return;

    for (final message in cubit.state.messages) {
      if (message.senderId != currentUserId && !message.isSeen) {
        markReceipt(message: message, markSeen: true);
      }
    }
  }
}
