// شرح: هذا الملف مسؤول عن Reconnect داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension ReconnectPart on ChatHandler {
  Future<void> reconnect() async {
    if (cubit.isClosed) return;

    if (loadedMessages.isEmpty) {
      await start();
      return;
    }

    final currentRequestId = ++startRequestId;
    cubit.emit(
      cubit.state.copyWith(connectionStatus: ChatConnectionStatus.connecting),
    );

    incomingCatchUpRetryTimer?.cancel();
    incomingCatchUpRetryTimer = null;
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    isCatchingUpIncoming = false;

    final partnerId = otherUserId;
    final userId = currentUserId;
    if (partnerId == null || partnerId.isEmpty || userId.isEmpty) {
      await start();
      return;
    }

    await connectIncomingMessageStream(partnerId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;
    await connectOwnMessageStatusStream(partnerId, userId, currentRequestId);
    if (cubit.isClosed || currentRequestId != startRequestId) return;

    final latestCursor = latestIncomingSubmittedCursor();
    if (latestCursor != null) {
      queueIncomingCatchUp(latestCursor, countAsLive: true);
    }
  }
}
