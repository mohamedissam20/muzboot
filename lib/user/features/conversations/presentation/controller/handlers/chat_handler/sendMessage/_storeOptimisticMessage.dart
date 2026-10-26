// شرح: إضافة الرسالة المؤقتة إلى الحالة وعرضها فورًا، مع زيادة عدد الرسائل الظاهرة عند كونها جديدة.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension StoreOptimisticMessagePart on ChatHandler {
  String _storeOptimisticMessage(MessageEntity message) {
    final key = cacheKey(message);
    if (!loadedMessages.containsKey(key)) visibleCount++;
    loadedMessages[key] = message;
    emitMessages(loadingState: SuccessfulLoading());
    return key;
  }
}
