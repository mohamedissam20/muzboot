import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/pending_messages_repository_abstraction.dart';

class SavePendingMessageUseCase {
  final PendingMessagesRepositoryAbstraction repository;

  const SavePendingMessageUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String userId,
    required String conversationId,
    required MessageEntity message,
  }) {
    return repository.savePendingMessage(
      userId: userId,
      conversationId: conversationId,
      message: message,
    );
  }
}
