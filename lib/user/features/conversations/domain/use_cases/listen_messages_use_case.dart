import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';

class ListenMessagesUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const ListenMessagesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> call({required String conversationId, required CancelToken cancelToken}) {
    return repositoryAbstraction.listenMessages(conversationId: conversationId, cancelToken: cancelToken);
  }
}
