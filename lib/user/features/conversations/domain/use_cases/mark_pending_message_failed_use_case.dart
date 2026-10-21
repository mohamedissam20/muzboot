import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/pending_messages_repository_abstraction.dart';

class MarkPendingMessageFailedUseCase {
  final PendingMessagesRepositoryAbstraction repository;

  const MarkPendingMessageFailedUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String userId,
    required String conversationId,
    required String messageId,
  }) {
    return repository.markPendingMessageFailed(
      userId: userId,
      conversationId: conversationId,
      messageId: messageId,
    );
  }
}
