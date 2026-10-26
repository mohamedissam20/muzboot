// شرح: هذا الملف مسؤول عن Mark Message Send Failed داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MarkMessageSendFailedPart on ChatHandler {
  void markMessageSendFailed(String key) {
    if (cubit.isClosed) return;
    final message = loadedMessages[key];
    if (message == null || !message.isPending) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    final failedMessage = message.copyWith(isPending: false, isFailed: true);
    loadedMessages[key] = failedMessage;
    final recipientId = otherUserId;
    if (recipientId != null && recipientId.isNotEmpty) {
      unawaited(() async {
        await persistPendingMessage(failedMessage, recipientId);
      }());
    }
    emitMessages(loadingState: SuccessfulLoading());
  }
}
