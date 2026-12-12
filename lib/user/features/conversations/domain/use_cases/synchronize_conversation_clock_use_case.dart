import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class SynchronizeConversationClockUseCase {
  final ConversationsRepositoryAbstraction repository;

  const SynchronizeConversationClockUseCase({required this.repository});

  Future<Either<Failure, DateTime>> call({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repository.synchronizeConversationClock(
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
