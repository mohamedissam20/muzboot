// شرح: إنشاء رسالة محلية مؤقتة بالوقت والمعرف والنوع المحدد قبل طلب الخادم.
// هذه خطوة مستقلة من sendMessage، وتحافظ على حالة ChatHandler وتسلسل المعالجة الأصلي.
part of '../../chat_handler.dart';

extension CreateOptimisticMessagePart on ChatHandler {
  MessageEntity _createOptimisticMessage(
    String content,
    MessageType type,
    String senderId,
    DateTime createdAt,
  ) => MessageModel(
    id: createMessageId(createdAt.millisecondsSinceEpoch),
    content: content,
    type: type,
    senderId: senderId,
    createdAt: createdAt,
    submittedAt: createdAt,
    deliveredAt: null,
    isSeen: false,
    isPending: true,
  );
}
