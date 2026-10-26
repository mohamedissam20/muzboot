// شرح: هذا الملف مسؤول عن Discard Pending Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension DiscardPendingMessagesPart on ChatHandler {
  void discardPendingMessages(Iterable<String> messageIds) {
    final ids = messageIds.toSet().toList(growable: false);
    if (ids.isEmpty || currentUserId.isEmpty) return;
    unawaited(
      pendingMessagesLocalDataSource
          .deleteMany(
            accountId: currentUserId,
            conversationId: cubit.conversationId,
            messageIds: ids,
          )
          .catchError((_) {}),
    );
  }
}
