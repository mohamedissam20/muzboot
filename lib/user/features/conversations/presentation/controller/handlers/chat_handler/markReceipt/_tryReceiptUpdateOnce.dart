// شرح: تنفيذ محاولة واحدة لتحديث إيصال القراءة أو التسليم، وتحويل الخطأ إلى نتيجة فشل قابلة لإعادة المحاولة.
// وظيفة فرعية صغيرة من markReceipt لتسهيل متابعة التنفيذ.
part of '../../chat_handler.dart';

extension TryReceiptUpdateOncePart on ChatHandler {
  Future<bool> _tryReceiptUpdateOnce({
    required String viewerId,
    required String senderId,
    required String messageId,
    required bool markDeliveredAt,
    required DateTime? deliveredAt,
    required bool markSeen,
    required CancelToken token,
  }) async {
    try {
      final result = await updateMessageReceiptUseCase.call(
        viewerId: viewerId,
        conversationId: cubit.conversationId,
        senderId: senderId,
        messageId: messageId,
        markDeliveredAt: markDeliveredAt,
        deliveredAt: deliveredAt,
        markSeen: markSeen,
        cancelToken: token,
      );
      return result.fold((_) => false, (value) => value);
    } catch (_) {
      return false;
    }
  }
}
