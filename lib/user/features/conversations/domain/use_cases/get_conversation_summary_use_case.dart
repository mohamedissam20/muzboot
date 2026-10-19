import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/entities/conversation_summary_entity.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class GetConversationSummaryUseCase {
  final ConversationsRepositoryAbstraction repository;

  const GetConversationSummaryUseCase({required this.repository});

  Future<Either<Failure, ConversationSummaryEntity>> call({
    required String userId,
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return repository.getConversationSummary(
      userId: userId,
      conversationId: conversationId,
      cancelToken: cancelToken,
    );
  }
}
