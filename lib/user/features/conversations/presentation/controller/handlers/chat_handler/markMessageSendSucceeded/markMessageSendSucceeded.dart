// شرح: هذا الملف مسؤول عن Mark Message Send Succeeded داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MarkMessageSendSucceededPart on ChatHandler {
  void markMessageSendSucceeded({
    required String key,
    required MessageEntity message,
  }) {
    final currentMessage = findStoredMessage(key);
    if (currentMessage == null) return;

    sendFailureTimers.remove(key)?.cancel();
    sendCancelTokens.remove(key)?.cancel();
    storeMessage(
      mergeMessage(
        message,
        currentMessage,
      ).copyWith(isPending: false, isFailed: false),
    );
    discardPendingMessages([message.id]);
    emitMessages(loadingState: SuccessfulLoading());
  }
}
