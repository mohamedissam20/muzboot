// شرح: هذا الملف ينسق إعادة إرسال رسالة محفوظة: يتحقق من هوية الطرفين، يجهز الرسالة، يحفظ تحديثها محليًا ثم يرسلها.
// تجهيز الرسالة والحفظ والإرسال الفعلي مقسمة لخطوات صغيرة في المجلد نفسه.
part of '../../chat_handler.dart';

extension PrivateAttemptMessageSendPart on ChatHandler {
  Future<void> _attemptMessageSend(MessageEntity message, String key) async {
    final senderId = currentUserId;
    final recipientId = otherUserId;
    if (cubit.isClosed ||
        senderId.isEmpty ||
        recipientId == null ||
        recipientId.isEmpty) {
      return;
    }
    final pending = _prepareMessageForSend(senderId, key);
    if (pending == null) return;
    if (!await _persistMessageBeforeSend(pending, recipientId, key) ||
        cubit.isClosed) {
      return;
    }
    await _sendPreparedMessage(pending, recipientId, key);
  }
}
