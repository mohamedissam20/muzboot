// شرح: يبدأ استدراك الرسائل الواردة ويجهز رمز إلغاء خاصًا به.
// حلقة الصفحات والتنظيف النهائي منفصلان، وتظل هنا إدارة بداية العملية ونهايتها فقط.
part of '../../chat_handler.dart';

extension CatchUpIncomingMessagesPart on ChatHandler {
  Future<void> catchUpIncomingMessages() async {
    final userId = currentUserId;
    final partnerId = otherUserId;
    final requestId = startRequestId;
    if (cubit.isClosed ||
        userId.isEmpty ||
        partnerId == null ||
        partnerId.isEmpty ||
        incomingStreamCursor == null) {
      return;
    }
    if (isCatchingUpIncoming) {
      return;
    }
    isCatchingUpIncoming = true;
    final completer = Completer<void>();
    incomingCatchUpCompleter = completer;
    final token = CancelToken();
    incomingCatchUpCancelToken = token;
    var failed = false;
    try {
      failed = await _catchUpIncomingUntilTarget(
        userId,
        partnerId,
        requestId,
        token,
      );
    } finally {
      _finishIncomingCatchUp(requestId, token, failed);
      if (identical(incomingCatchUpCompleter, completer)) {
        incomingCatchUpCompleter = null;
      }
      if (!completer.isCompleted) completer.complete();
    }
  }
}
