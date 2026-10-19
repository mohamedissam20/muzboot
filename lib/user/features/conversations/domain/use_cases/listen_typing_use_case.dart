import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class ListenTypingUseCase {
  final ConversationsRepositoryAbstraction repository;

  const ListenTypingUseCase({required this.repository});

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> call({
    required String conversationId,
    required CancelToken cancelToken,
  }) {
    return repository.listenTyping(
      conversationId: conversationId,
      cancelToken: cancelToken,
    );
  }
}
