// شرح: تنفيذ طلب إيصال التسليم أو القراءة مع ثلاث محاولات، ثم إزالة رمز العملية عند انتهائها.
// خطوة صغيرة منفصلة ضمن markReceipt، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension RetryReceiptUpdatePart on ChatHandler {
  Future<void> _retryReceiptUpdate({
    required String viewerId,
    required String senderId,
    required String messageId,
    required String key,
    required bool markSeen,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required String actionKey,
    required CancelToken token,
  }) async {
    try {
      for (var attempt = 0; attempt < 3; attempt++) {
        if (cubit.isClosed || token.isCancelled) return;
        final succeeded = await _tryReceiptUpdateOnce(
          viewerId: viewerId,
          senderId: senderId,
          messageId: messageId,
          markDeliveredAt: markDeliveredAt,
          deliveredAt: deliveredAt,
          markSeen: markSeen,
          token: token,
        );
        if (succeeded) {
          if (markSeen) markMessageLocallySeen(key);
          return;
        }
        if (attempt == 2 || token.isCancelled) return;
        await Future<void>.delayed(Duration(seconds: 1 << attempt));
      }
    } finally {
      if (identical(receiptTokens[actionKey], token)) {
        receiptTokens.remove(actionKey);
      }
    }
  }
}
