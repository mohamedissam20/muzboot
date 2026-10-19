import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class SetTypingUseCase {
  final ConversationsRepositoryAbstraction repository;

  const SetTypingUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String conversationId,
    required String userId,
    required bool isTyping,
    required CancelToken cancelToken,
  }) {
    return repository.setTyping(
      conversationId: conversationId,
      userId: userId,
      isTyping: isTyping,
      cancelToken: cancelToken,
    );
  }
}
