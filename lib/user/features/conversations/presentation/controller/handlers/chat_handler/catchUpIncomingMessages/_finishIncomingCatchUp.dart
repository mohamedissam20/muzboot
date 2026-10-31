// شرح: تنظيف رمز الاستدراك الحالي، ثم جدولة إعادة المحاولة أو متابعة الاستدراك إذا بقيت رسائل.
// هذه خطوة صغيرة مفصولة لتسهيل فهمها ومراجعتها، وتستخدم نفس حالة ChatHandler دون نسخ أو تغيير في تدفق البيانات.
part of '../../chat_handler.dart';

extension FinishIncomingCatchUpPart on ChatHandler {
  void _finishIncomingCatchUp(int requestId, CancelToken token, bool failed) {
    if (identical(incomingCatchUpCancelToken, token)) {
      incomingCatchUpCancelToken = null;
    }
    if (requestId != startRequestId) {
      return;
    }
    isCatchingUpIncoming = false;
    final cursor = incomingStreamCursor;
    final target = incomingCatchUpTarget;
    if (cubit.isClosed ||
        cursor == null ||
        target == null ||
        compareCursors(target, cursor) <= 0) {
      return;
    }
    if (failed) {
      incomingCatchUpRetryTimer?.cancel();
      incomingCatchUpRetryTimer = Timer(
        const Duration(seconds: 5),
        () => unawaited(catchUpIncomingMessages()),
      );
      return;
    }
    if (!cubit.state.isLoadingOlder) {
      unawaited(catchUpIncomingMessages());
    }
  }
}
