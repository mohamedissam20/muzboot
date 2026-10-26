// شرح: هذا الملف مسؤول عن Load Pending Messages داخل ChatHandler.
// راجع هذا الجزء وحده لفهم هذه الوظيفة؛ تفاصيلها محفوظة هنا بدل ازدحام الملف الرئيسي.
// الحالة والاعتماديات ما زالت مملوكة للـChatHandler، لذلك لا توجد نسخة بيانات إضافية ولا تغيير في ترتيب التنفيذ.
part of '../../chat_handler.dart';

extension LoadPendingMessagesPart on ChatHandler {
  Future<String?> loadPendingMessages({int? createdAtInclusive}) async {
    try {
      final pendingMessages = await pendingMessagesLocalDataSource.getAfter(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        createdAtInclusive: createdAtInclusive,
      );
      final confirmedIds = <String>[];

      for (final localMessage in pendingMessages) {
        final message = localMessage.message;
        final key = cacheKey(message);
        final currentMessage = loadedMessages[key];

        // The page or live status stream already confirmed this message.
        if (currentMessage != null &&
            !currentMessage.isPending &&
            !currentMessage.isFailed) {
          confirmedIds.add(message.id);
          continue;
        }
        // Do not turn an active send in this chat into a retryable failure.
        if (currentMessage?.isPending == true) continue;

        if (currentMessage == null) visibleCount++;
        loadedMessages[key] = message;
      }

      await pendingMessagesLocalDataSource.deleteMany(
        accountId: currentUserId,
        conversationId: cubit.conversationId,
        messageIds: confirmedIds,
      );
      return null;
    } catch (error, stackTrace) {
      return FailureMapper.fromObject(error, stackTrace).message;
    }
  }
}
