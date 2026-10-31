// شرح: إضافة الرسالة المؤقتة لقائمة العرض فورًا.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension StoreOptimisticMessagePart on ChatHandler {
  String _storeOptimisticMessage(MessageEntity message) {
    final key = cacheKey(message);
    storeMessage(message, showIfUnknown: true);
    emitMessages(loadingState: SuccessfulLoading());
    return key;
  }
}
