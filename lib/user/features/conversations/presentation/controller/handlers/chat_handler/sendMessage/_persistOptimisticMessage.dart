// شرح: حفظ الرسالة محليًا قبل إرسالها، وتحويلها إلى failed وإظهار التنبيه إذا فشل الحفظ.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension PersistOptimisticMessagePart on ChatHandler {
  Future<bool> _persistOptimisticMessage(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final failure = await persistPendingMessage(message, recipientId);
    if (failure == null) return true;
    if (!cubit.isClosed) {
      loadedMessages[key] = message.copyWith(isPending: false, isFailed: true);
      emitMessages(loadingState: SuccessfulLoading());
      showToast(
        text: 'Could not save the message locally: $failure',
        state: ToastStates.error,
      );
    }
    return false;
  }
}
