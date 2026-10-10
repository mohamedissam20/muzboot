import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';

class ListenConversationsUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const ListenConversationsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> call({required String userId, required CancelToken cancelToken}) {
    return repositoryAbstraction.listenConversations(userId: userId, cancelToken: cancelToken);
  }
}
