// شرح: هذا الملف مسؤول عن Persist Pending Message داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension PersistPendingMessagePart on ChatHandler {
  Future<String?> persistPendingMessage(
    MessageEntity message,
    String recipientId,
  ) async {
    try {
      await pendingMessagesLocalDataSource.save(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        recipientId: recipientId,
        message: message,
      );
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }
}
