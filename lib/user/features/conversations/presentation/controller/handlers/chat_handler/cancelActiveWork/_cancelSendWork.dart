// شرح: إلغاء طلبات الإرسال ومؤقتات فشلها وتنظيف خرائط تتبعها.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension CancelSendWorkPart on ChatHandler {
  void _cancelSendWork() {
    for (final token in sendCancelTokens.values) {
      token.cancel();
    }
    sendCancelTokens.clear();
    for (final timer in sendFailureTimers.values) {
      timer.cancel();
    }
    sendFailureTimers.clear();
  }
}
