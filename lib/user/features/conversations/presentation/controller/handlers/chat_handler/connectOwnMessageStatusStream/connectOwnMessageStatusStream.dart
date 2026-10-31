// شرح: هذا الملف مسؤول عن Connect Own Message Status Stream داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension ConnectOwnMessageStatusStreamPart on ChatHandler {
  Future<void> connectOwnMessageStatusStream(
    String messageOwnerId,
    String senderId,
    int currentRequestId,
  ) async {
    ownStatusListenCancelToken?.cancel();
    await ownStatusSubscription?.cancel();
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final cancelToken = CancelToken();
    ownStatusListenCancelToken = cancelToken;
    final result = await listenMessagesUseCase.call(
      viewerId: messageOwnerId,
      conversationId: cubit.conversationId,
      senderId: senderId,
      cancelToken: cancelToken,
    );
    if (cubit.isClosed ||
        cancelToken.isCancelled ||
        currentRequestId != startRequestId) {
      return;
    }

    result.fold(
      (_) {
        completeInitialOwnStatusSnapshotReadiness(currentRequestId);
      },
      (stream) {
        ownStatusSubscription = stream.listen(
          (snapshotResult) {
            if (cubit.isClosed ||
                cancelToken.isCancelled ||
                currentRequestId != startRequestId) {
              return;
            }
            snapshotResult.fold((_) {}, handleOwnMessageStatusSnapshot);
            completeInitialOwnStatusSnapshotReadiness(currentRequestId);
          },
          onError: (_) {
            completeInitialOwnStatusSnapshotReadiness(currentRequestId);
          },
        );
      },
    );
  }
}
