import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';

abstract class PendingMessagesRepositoryAbstraction {
  Future<Either<Failure, List<MessageEntity>>> getPendingMessages({
    required String userId,
    required String conversationId,
  });

  Future<Either<Failure, bool>> savePendingMessage({
    required String userId,
    required String conversationId,
    required MessageEntity message,
  });

  Future<Either<Failure, bool>> markPendingMessageFailed({
    required String userId,
    required String conversationId,
    required String messageId,
  });

  Future<Either<Failure, bool>> deletePendingMessage({
    required String userId,
    required String conversationId,
    required String messageId,
  });
}
