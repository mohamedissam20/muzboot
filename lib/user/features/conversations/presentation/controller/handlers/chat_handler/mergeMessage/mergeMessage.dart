// شرح: هذا الملف مسؤول عن Merge Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension MergeMessagePart on ChatHandler {
  MessageEntity mergeMessage(
    MessageEntity incomingMessage,
    MessageEntity? currentMessage,
  ) {
    if (currentMessage == null) return incomingMessage;

    final inDelivered = incomingMessage.deliveredAt;
    final curDelivered = currentMessage.deliveredAt;
    final deliveredAt = inDelivered == null
        ? curDelivered
        : (curDelivered == null || inDelivered.isAfter(curDelivered)
              ? inDelivered
              : curDelivered);

    final submittedAt =
        incomingMessage.submittedAt.isAfter(currentMessage.submittedAt)
        ? incomingMessage.submittedAt
        : currentMessage.submittedAt;

    return incomingMessage.copyWith(
      deliveredAt: deliveredAt,
      submittedAt: submittedAt,
      isSeen: incomingMessage.isSeen || currentMessage.isSeen,
      isPending: false,
      isFailed: false,
    );
  }
}
