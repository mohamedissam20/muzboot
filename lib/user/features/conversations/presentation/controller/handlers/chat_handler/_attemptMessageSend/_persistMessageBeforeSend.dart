// شرح: حفظ حالة الرسالة المعلقة محليًا قبل الإرسال، وعرض الفشل إذا تعذر الحفظ.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension PersistMessageBeforeSendPart on ChatHandler {
  Future<bool> _persistMessageBeforeSend(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final failure = await persistPendingMessage(message, recipientId);
    if (failure == null) return true;
    final current = findStoredMessage(key);
    if (current != null) {
      storeMessage(current.copyWith(isPending: false, isFailed: true));
    }
    emitMessages(loadingState: SuccessfulLoading());
    showToast(
      text: 'Could not save the message locally: $failure',
      state: ToastStates.error,
    );
    return false;
  }
}
