import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/failures/failure.dart';
import '../entities/page_cursor.dart';
import '../repository_abstraction/conversations_repository_abstraction.dart';

class GetOlderMessagesUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const GetOlderMessagesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ChatPage>> call({
    required String messageOwnerId,
    required String conversationId,
    required String senderId,
    required String orderBy,
    ChatPaginationCursor? cursor,
    int pageSize = 50,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getMessagesPage(
      messageOwnerId: messageOwnerId,
      conversationId: conversationId,
      senderId: senderId,
      orderBy: orderBy,
      cursor: cursor,
      pageSize: pageSize,
      cancelToken: cancelToken,
    );
  }
}
