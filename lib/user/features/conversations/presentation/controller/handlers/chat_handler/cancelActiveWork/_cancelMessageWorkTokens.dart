// شرح: إلغاء رموز طلبات المحادثة وإعادة ضبط مؤشرات الاستدراك الجاري.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension CancelMessageWorkTokensPart on ChatHandler {
  void _cancelMessageWorkTokens() {
    summaryCancelToken?.cancel();
    messageListenCancelToken?.cancel();
    ownStatusListenCancelToken?.cancel();
    loadCancelToken?.cancel();
    olderCancelToken?.cancel();
    incomingCatchUpCancelToken?.cancel();
    incomingCatchUpCancelToken = null;
    incomingCatchUpTarget = null;
    countIncomingCatchUpAsLive = false;
    isCatchingUpIncoming = false;
  }
}
