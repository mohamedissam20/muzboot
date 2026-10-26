// شرح: هذا الملف يتحقق من صلاحية تحديث الإيصال ويجهز رمز الطلب، ثم يفوض المحاولات لشغل منفصل.
// بذلك تبقى هذه الميثود مسؤولة عن بدء العملية فقط.
part of '../../chat_handler.dart';

extension MarkReceiptPart on ChatHandler {
  void markReceipt({required MessageEntity message, required bool markSeen}) {
    final viewerId = currentUserId;
    final senderId = message.senderId;
    if (viewerId.isEmpty || senderId.isEmpty || senderId == viewerId) return;
    final key = cacheKey(message);
    final actionKey = '$key/${markSeen ? 'seen' : 'delivered'}';
    if (receiptTokens.containsKey(actionKey)) return;
    final markDeliveredAt = markSeen ? message.deliveredAt == null : true;
    final deliveredAt = markDeliveredAt
        ? DateTime.fromMillisecondsSinceEpoch(_nextLocalTimelineTimestamp())
        : null;
    final token = CancelToken();
    receiptTokens[actionKey] = token;
    unawaited(
      _retryReceiptUpdate(
        viewerId: viewerId,
        senderId: senderId,
        messageId: message.id,
        key: key,
        markSeen: markSeen,
        markDeliveredAt: markDeliveredAt,
        deliveredAt: deliveredAt,
        actionKey: actionKey,
        token: token,
      ),
    );
  }
}
