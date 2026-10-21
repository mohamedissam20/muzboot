import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/pending_messages_repository_abstraction.dart';

class GetPendingMessagesUseCase {
  final PendingMessagesRepositoryAbstraction repository;

  const GetPendingMessagesUseCase({required this.repository});

  Future<Either<Failure, List<MessageEntity>>> call({
    required String userId,
    required String conversationId,
  }) {
    return repository.getPendingMessages(
      userId: userId,
      conversationId: conversationId,
    );
  }
}
