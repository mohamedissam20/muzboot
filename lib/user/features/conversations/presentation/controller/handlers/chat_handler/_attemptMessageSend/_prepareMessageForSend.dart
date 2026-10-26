// شرح: التحقق من أن الرسالة ما زالت تخص المستخدم، وإعادة ضبط مؤقتها وتجهيزها كرسالة قيد الإرسال.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension PrepareMessageForSendPart on ChatHandler {
  MessageEntity? _prepareMessageForSend(String senderId, String key) {
    final latest = loadedMessages[key];
    if (latest == null || latest.senderId != senderId) return null;
    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    final pending = latest.copyWith(isPending: true, isFailed: false);
    loadedMessages[key] = pending;
    return pending;
  }
}
