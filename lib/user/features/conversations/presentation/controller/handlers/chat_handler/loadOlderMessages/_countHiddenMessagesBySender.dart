// شرح: حساب عدد الرسائل المخفية حاليًا لكل مرسل لاستخدامه عند تحديد حجم الصفحة التالية.
// هذه خطوة مستقلة من تحميل الصفحة القديمة، وتستخدم نفس حالة ChatHandler دون تغيير الواجهة أو ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension CountHiddenMessagesBySenderPart on ChatHandler {
  Map<String, int> _countHiddenMessagesBySender(
    List<MessageEntity> messages,
    int hiddenCount,
  ) {
    final counts = <String, int>{};
    for (final message in messages.take(hiddenCount)) {
      counts.update(message.senderId, (count) => count + 1, ifAbsent: () => 1);
    }
    return counts;
  }
}
