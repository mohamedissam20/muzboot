// شرح: هذا الملف مسؤول عن Retry Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension RetryMessagePart on ChatHandler {
  void retryMessage(MessageEntity message) {
    if (cubit.isClosed || !message.isFailed) return;
    final key = cacheKey(message);
    final loadedMessage = findStoredMessage(key);
    if (loadedMessage == null || !loadedMessage.isFailed) return;
    unawaited(attemptMessageSend(loadedMessage));
  }
}
