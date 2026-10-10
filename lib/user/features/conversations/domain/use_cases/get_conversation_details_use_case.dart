import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class GetConversationDetailsUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;

  const GetConversationDetailsUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ConversationEntity>> call({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getConversationDetails(
      conversationId: conversationId,
      cancelToken: cancelToken,
    );
  }
}
