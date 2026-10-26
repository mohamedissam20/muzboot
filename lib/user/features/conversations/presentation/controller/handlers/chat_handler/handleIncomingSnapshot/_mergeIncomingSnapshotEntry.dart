// شرح: تحويل سجل واحد من snapshot إلى رسالة، ودمجها مع النسخة المحلية، وإبقاء الرسائل غير المستلمة خارج العرض.
// هذه خطوة مستقلة من handleIncomingSnapshot، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension MergeIncomingSnapshotEntryPart on ChatHandler {
  bool _mergeIncomingSnapshotEntry(
    String id,
    dynamic rawValue,
    String partnerId,
    List<MessageEntity> messages,
  ) {
    if (rawValue is! Map) return false;
    try {
      final data = Map<String, dynamic>.from(rawValue)
        ..[MessageModel.idEndPoint] = id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => partnerId);
      final message = MessageModel.fromJson(data);
      final key = cacheKey(message);
      final previous = loadedMessages[key];
      final merged = mergeMessage(message, previous);
      if (merged.deliveredAt == null) {
        updateIncomingReceipt(merged);
        return false;
      }
      loadedMessages[key] = merged;
      messages.add(merged);
      return previous == null;
    } catch (_) {
      return false;
    }
  }
}
