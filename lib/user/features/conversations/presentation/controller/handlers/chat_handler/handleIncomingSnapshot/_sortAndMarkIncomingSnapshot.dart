// شرح: ترتيب الرسائل الصالحة حسب وقت الإرسال ثم تحديث إيصالاتها.
// هذه خطوة مستقلة من handleIncomingSnapshot، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension SortAndMarkIncomingSnapshotPart on ChatHandler {
  void _sortAndMarkIncomingSnapshot(List<MessageEntity> messages) {
    messages.sort((a, b) {
      final result = a.submittedAt.compareTo(b.submittedAt);
      return result != 0 ? result : a.id.compareTo(b.id);
    });
    for (final message in messages) {
      updateIncomingReceipt(message);
    }
  }
}
