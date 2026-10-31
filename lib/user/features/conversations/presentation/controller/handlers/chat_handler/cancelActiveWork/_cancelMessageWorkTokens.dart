// شرح: إلغاء رموز طلبات المحادثة وإعادة ضبط مؤشرات الاستدراك الجاري.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension CancelMessageWorkTokensPart on ChatHandler {
  void _cancelMessageWorkTokens() {
    completeInitialStartStreamReadiness();
    summaryCancelToken?.cancel();
    messageListenCancelToken?.cancel();
    ownStatusListenCancelToken?.cancel();
    loadCancelToken?.cancel();
    olderCancelToken?.cancel();
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    incomingCatchUpTarget = null;
    isCatchingUpIncoming = false;
    isInitialStartSyncing = false;
    final catchUpCompleter = incomingCatchUpCompleter;
    if (catchUpCompleter != null && !catchUpCompleter.isCompleted) {
      catchUpCompleter.complete();
    }
    incomingCatchUpCompleter = null;
  }
}
