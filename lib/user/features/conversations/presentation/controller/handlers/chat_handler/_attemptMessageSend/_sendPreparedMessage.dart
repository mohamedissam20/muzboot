// شرح: إرسال الرسالة الجاهزة للخادم، وضبط مهلة الفشل والتعامل مع النجاح أو الرفض أو الاستثناء.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension SendPreparedMessagePart on ChatHandler {
  Future<void> _sendPreparedMessage(
    MessageEntity message,
    String recipientId,
    String key,
  ) async {
    final token = CancelToken();
    sendCancelTokens[key] = token;
    emitMessages(loadingState: SuccessfulLoading());
    sendFailureTimers[key] = Timer(
      ChatHandler.sendFailureDelay,
      () => markMessageSendFailed(key),
    );
    try {
      final result = await sendMessageUseCase.call(
        conversationId: cubit.conversationId,
        recipientId: recipientId,
        message: message,
        cancelToken: token,
      );
      if (cubit.isClosed || token.isCancelled) return;
      result.fold(
        (_) => markMessageSendFailed(key),
        (sent) => markMessageSendSucceeded(key: key, message: sent),
      );
    } catch (_) {
      if (!cubit.isClosed && !token.isCancelled) markMessageSendFailed(key);
    }
  }
}
