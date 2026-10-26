// شرح: ترتيب الرسائل الواردة من الصفحة ثم تحديث إيصالاتها بعد اكتمال الدمج.
// هذه خطوة صغيرة مفصولة لتسهيل تتبع منطق ChatHandler، من دون تغيير حالة الرسائل أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension SortAndMarkPageIncomingPart on ChatHandler {
  void _sortAndMarkPageIncoming(List<MessageEntity> incoming) {
    incoming.sort((a, b) {
      final result = a.submittedAt.compareTo(b.submittedAt);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
    for (final message in incoming) {
      updateIncomingReceipt(message);
    }
  }
}
