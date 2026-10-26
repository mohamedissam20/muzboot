// شرح: إلغاء طلبات إيصالات القراءة والتسليم وتنظيف رموزها.
// خطوة صغيرة منفصلة ضمن cancelActiveWork، وتستعمل بيانات ChatHandler الحالية كما هي.
part of '../../chat_handler.dart';

extension CancelReceiptWorkPart on ChatHandler {
  void _cancelReceiptWork() {
    for (final token in receiptTokens.values) {
      token.cancel();
    }
    receiptTokens.clear();
  }
}
