import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class UpdatePresenceUseCase {
  final ConversationsRepositoryAbstraction repository;

  const UpdatePresenceUseCase({required this.repository});

  Future<Either<Failure, bool>> call({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repository.updatePresence(userId: userId, cancelToken: cancelToken);
  }
}
