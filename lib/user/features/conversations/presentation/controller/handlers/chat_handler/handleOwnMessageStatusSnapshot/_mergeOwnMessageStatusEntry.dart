// شرح: معالجة سجل واحد من تحديث حالة رسائل المستخدم، ودمجه وإلغاء مؤقته عند تأكيد الإرسال.
// خطوة صغيرة منفصلة ضمن handleOwnMessageStatusSnapshot، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension MergeOwnMessageStatusEntryPart on ChatHandler {
  bool _mergeOwnMessageStatusEntry(
    MapEntry<String, dynamic> entry,
    List<String> confirmedIds,
    List<MessageEntity> presentationMessages,
    int? latestKnownOwnTimestamp,
  ) {
    if (entry.value is! Map) return false;
    try {
      final data = Map<String, dynamic>.from(entry.value as Map)
        ..[MessageModel.idEndPoint] = entry.key
        ..putIfAbsent(MessageModel.senderIdEndPoint, () => currentUserId);
      final server = MessageModel.fromJson(data);
      final key = cacheKey(server);
      confirmedIds.add(server.id);
      final presentationIndex = presentationMessageIndex(
        presentationMessages,
        key,
      );
      final current = presentationIndex >= 0
          ? presentationMessages[presentationIndex]
          : paginationBuffer[key];
      if (current == null &&
          (latestKnownOwnTimestamp == null ||
              server.createdAt.millisecondsSinceEpoch <=
                  latestKnownOwnTimestamp)) {
        return false;
      }
      final merged = mergeMessage(server, current);
      final awaiting = current?.isPending == true || current?.isFailed == true;
      if (current != null &&
          merged.deliveredAt == current.deliveredAt &&
          merged.isSeen == current.isSeen &&
          !awaiting) {
        return false;
      }
      final confirmed = merged.copyWith(isPending: false, isFailed: false);
      if (presentationIndex >= 0) {
        presentationMessages[presentationIndex] = confirmed;
      } else if (paginationBuffer.containsKey(key)) {
        paginationBuffer[key] = confirmed;
      } else {
        presentationMessages.add(confirmed);
      }
      sendFailureTimers.remove(key)?.cancel();
      sendCancelTokens.remove(key)?.cancel();
      return true;
    } catch (_) {
      return false;
    }
  }
}
