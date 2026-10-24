import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/page_cursor.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class GetNewerMessagesUseCase {
  final ConversationsRepositoryAbstraction repository;

  const GetNewerMessagesUseCase({required this.repository});

  Future<Either<Failure, ChatPage>> call({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    return repository.getNewerMessagesPage(
      messageOwnerId: messageOwnerId,
      conversationId: conversationId,
      senderId: senderId,
      cursor: cursor,
      cancelToken: cancelToken,
    );
  }
}
