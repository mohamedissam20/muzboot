// شرح: هذا الملف يفتح استريم الرسائل الواردة للطرف الآخر. يلغي الاشتراك السابق، يطلب استريمًا جديدًا، ويتحقق من رقم الجلسة بعد كل انتظار.
// تفاصيل الإلغاء ومعالجة أحداث الاستريم والأخطاء موجودة في ملفات صغيرة بجواره.
part of '../../chat_handler.dart';

extension ConnectIncomingMessageStreamPart on ChatHandler {
  Future<void> connectIncomingMessageStream(
    String partnerId,
    int requestId,
  ) async {
    await _cancelPreviousIncomingStream();
    if (cubit.isClosed || requestId != startRequestId) return;
    final token = CancelToken();
    messageListenCancelToken = token;
    final result = await listenMessagesUseCase.call(
      viewerId: currentUserId,
      conversationId: cubit.conversationId,
      senderId: partnerId,
      cancelToken: token,
    );
    if (cubit.isClosed || token.isCancelled || requestId != startRequestId) {
      return;
    }
    result.fold((failure) {
      _emitIncomingStreamFailure(failure);
      completeInitialIncomingSnapshotReadiness(requestId);
    }, (stream) => _listenToIncomingSnapshots(stream, token, requestId));
  }
}
