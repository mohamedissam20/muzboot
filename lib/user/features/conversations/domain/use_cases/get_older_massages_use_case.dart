import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../core/failures/failure.dart';
import '../entities/page_cursor.dart';
import '../repository_abstraction/conversations_repository_abstraction.dart';

class GetOlderMessagesUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const GetOlderMessagesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ChatPage>> call({
    required String conversationId,
    required ChatPaginationCursor cursor,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getOlderMessages(
      conversationId: conversationId,
      cursor: cursor,
      cancelToken: cancelToken,
    );
  }
}