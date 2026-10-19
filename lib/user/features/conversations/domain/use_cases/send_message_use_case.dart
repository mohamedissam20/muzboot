import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/message_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class SendMessageUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const SendMessageUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, MessageEntity>> call({
    required String conversationId,
    required String recipientId,
    required MessageEntity message,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.sendMessage(
      conversationId: conversationId,
      senderId: message.senderId,
      recipientId: recipientId,
      message: message,
      cancelToken: cancelToken,
    );
  }
}
