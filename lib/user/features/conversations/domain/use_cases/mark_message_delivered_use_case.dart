import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class MarkMessageDeliveredUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const MarkMessageDeliveredUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, bool>> call({
    required String viewerId,
    required String conversationId,
    required String senderId,
    required String messageId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.markMessageDelivered(
      viewerId: viewerId,
      conversationId: conversationId,
      senderId: senderId,
      messageId: messageId,
      cancelToken: cancelToken,
    );
  }
}
