// شرح: هذا الملف مسؤول عن Attempt Message Send داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension AttemptMessageSendPart on ChatHandler {
  Future<void> attemptMessageSend(MessageEntity message) async {
    final key = cacheKey(message);
    if (!sendInFlightKeys.add(key)) return;

    try {
      await _attemptMessageSend(message, key);
    } finally {
      sendInFlightKeys.remove(key);
    }
  }
}
