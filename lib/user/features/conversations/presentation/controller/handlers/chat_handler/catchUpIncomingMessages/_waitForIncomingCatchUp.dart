// يستنى الاستدراك الحالي أو يبدأ استدراك الهدف المحفوظ حتى لا تنتهي دفعة الرسائل قبله.
part of '../../chat_handler.dart';

extension WaitForIncomingCatchUpPart on ChatHandler {
  bool get hasPendingIncomingCatchUp {
    final cursor = incomingStreamCursor;
    final target = incomingCatchUpTarget;
    return isCatchingUpIncoming ||
        (cursor != null &&
            target != null &&
            compareCursors(target, cursor) > 0);
  }

  Future<bool> waitForIncomingCatchUpToSettle() async {
    while (!cubit.isClosed) {
      final activeCatchUp = incomingCatchUpCompleter;
      if (activeCatchUp != null) {
        await activeCatchUp.future;
        if (incomingCatchUpRetryTimer != null) return false;
        continue;
      }

      final cursor = incomingStreamCursor;
      final target = incomingCatchUpTarget;
      if (cursor == null ||
          target == null ||
          compareCursors(target, cursor) <= 0) {
        return true;
      }

      incomingCatchUpRetryTimer?.cancel();
      incomingCatchUpRetryTimer = null;
      await catchUpIncomingMessages();
      if (incomingCatchUpRetryTimer != null) return false;
    }
    return false;
  }
}
