import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';
import '../entities/page_cursor.dart';

class GetOlderConversationsUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const GetOlderConversationsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ChatPage>> call({required String userId, required ChatPaginationCursor cursor, required CancelToken cancelToken}) {
    return repositoryAbstraction.getOlderConversations(userId: userId, cursor: cursor, cancelToken: cancelToken);
  }
}
