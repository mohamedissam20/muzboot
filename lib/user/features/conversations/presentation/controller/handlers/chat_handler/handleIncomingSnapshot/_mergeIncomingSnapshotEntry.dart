// شرح: تحويل سجل واحد من snapshot إلى رسالة، ودمجها مع النسخة المحلية، وإبقاء الرسائل غير المستلمة خارج العرض.
// هذه خطوة مستقلة من handleIncomingSnapshot، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension MergeIncomingSnapshotEntryPart on ChatHandler {
  void _mergeIncomingSnapshotEntry(
    String id,
    dynamic rawValue,
    String partnerId,
    List<MessageEntity> presentationMessages,
    List<MessageEntity> receivedMessages,
    List<MessageEntity> initialUnknownMessages,
  ) {
    if (rawValue is! Map) return;
    try {
      final data = Map<String, dynamic>.from(rawValue)
        ..[MessageModel.idEndPoint] = id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => partnerId);
      final message = MessageModel.fromJson(data);
      final key = cacheKey(message);
      final presentationIndex = presentationMessageIndex(
        presentationMessages,
        key,
      );
      final previous = presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key];
      final merged = mergeMessage(message, previous);
      if (merged.deliveredAt == null) {
        updateIncomingReceipt(merged);
        return;
      }
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = merged;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = merged;
      } else if (incomingStreamCursor == null) {
        initialUnknownMessages.add(merged);
      } else {
        final messageCursor = latestSubmittedCursor([merged]);
        if (messageCursor == null ||
            compareCursors(messageCursor, incomingStreamCursor!) <= 0) {
          return;
        }
        presentationMessages.add(merged);
      }
      receivedMessages.add(merged);
    } catch (_) {
      return;
    }
  }
}
