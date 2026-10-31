// شرح: تحويل عدد الرسائل المخفية لكل مرسل إلى أحجام الطلبين القادمين.
// خطوة محددة من loadOlderMessages، تستعمل الحالة الحالية دون إنشاء مخزن رسائل إضافي.
part of '../../chat_handler.dart';

extension GetOlderPageSizesPart on ChatHandler {
  Map<String, int> _getOlderPageSizes(
    List<MessageEntity> bufferedMessages,
    String userId,
    String partnerId,
  ) {
    final bufferedBySender = _countHiddenMessagesBySender(bufferedMessages);
    return {
      'own': (ChatHandler.pageSize - (bufferedBySender[userId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
      'incoming': (ChatHandler.pageSize - (bufferedBySender[partnerId] ?? 0))
          .clamp(0, ChatHandler.pageSize)
          .toInt(),
    };
  }
}
