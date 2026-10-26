// شرح: تحويل عدد الرسائل المخفية لكل مرسل إلى أحجام الطلبين القادمين.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension GetOlderPageSizesPart on ChatHandler {
  Map<String, int> _getOlderPageSizes(
    List<MessageEntity> messages,
    int hiddenCount,
    String userId,
    String partnerId,
  ) {
    final hiddenBySender = _countHiddenMessagesBySender(messages, hiddenCount);
    return {
      'own': (ChatHandler.pageSize - (hiddenBySender[userId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
      'incoming': (ChatHandler.pageSize - (hiddenBySender[partnerId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
    };
  }
}
