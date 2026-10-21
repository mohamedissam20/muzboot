import '../models/message_model.dart';

abstract class PendingMessagesLocalDataSourceAbstraction {
  Future<List<MessageModel>> getPendingMessages({
    required String userId,
    required String conversationId,
  });

  Future<void> savePendingMessage({
    required String userId,
    required String conversationId,
    required MessageModel message,
  });

  Future<void> markPendingMessageFailed({
    required String userId,
    required String conversationId,
    required String messageId,
  });

  Future<void> deletePendingMessage({
    required String userId,
    required String conversationId,
    required String messageId,
  });
}
