// شرح: هذا الملف ينسق تنظيف العمل النشط عند إعادة تشغيل المحادثة أو إغلاقها.
// كل مجموعة موارد لها خطوة صغيرة مستقلة لتسهيل معرفة ما يتم إلغاؤه.
part of '../../chat_handler.dart';

extension CancelActiveWorkPart on ChatHandler {
  Future<void> cancelActiveWork() async {
    await statusHandler.stop();
    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    _cancelMessageWorkTokens();
    _cancelSendWork();
    _cancelReceiptWork();
    final oldMessageSubscription = messageSubscription;
    final oldStatusSubscription = ownStatusSubscription;
    messageSubscription = null;
    ownStatusSubscription = null;
    await oldMessageSubscription?.cancel();
    await oldStatusSubscription?.cancel();
  }
}
