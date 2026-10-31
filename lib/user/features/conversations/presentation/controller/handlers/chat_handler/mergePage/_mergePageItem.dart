// شرح: تحويل عنصر واحد من الصفحة ودمجه، مع تطبيق قاعدة إخفاء الوارد غير المستلم وإزالة حالة الرسائل الصادرة المؤكدة.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MergePageItemPart on ChatHandler {
  int _mergePageItem(
    ChatPageItem item,
    String senderId,
    List<MessageEntity> incoming,
    List<String> confirmedOutgoingIds,
    List<MessageEntity> candidates,
    List<MessageEntity> presentationMessages,
    bool showNewMessagesInPresentation,
  ) {
    try {
      final data = Map<String, dynamic>.from(item.data)
        ..[MessageModel.idEndPoint] = item.id
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => senderId);
      final message = MessageModel.fromJson(data);
      final key = cacheKey(message);
      final candidateIndex = candidates.indexWhere(
        (current) => cacheKey(current) == key,
      );
      final presentationIndex = presentationMessages.indexWhere(
        (current) => cacheKey(current) == key,
      );
      final previous = candidateIndex >= 0
          ? candidates[candidateIndex]
          : presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key] ?? findStoredMessage(key);
      final merged = mergeMessage(message, previous);
      if (senderId != currentUserId && merged.deliveredAt == null) {
        updateIncomingReceipt(merged);
        return 0;
      }
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = merged;
      } else if (candidateIndex >= 0) {
        candidates[candidateIndex] = merged;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = merged;
      } else if (showNewMessagesInPresentation) {
        presentationMessages.add(merged);
      } else {
        candidates.add(merged);
      }
      if (senderId == currentUserId) {
        confirmedOutgoingIds.add(message.id);
        if (previous?.isPending == true || previous?.isFailed == true) {
          sendFailureTimers.remove(key)?.cancel();
          sendCancelTokens.remove(key)?.cancel();
        }
        return 0;
      }
      incoming.add(merged);
      return previous == null ? 1 : 0;
    } catch (_) {
      return 0;
    }
  }
}
