import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

class ListenPresenceUseCase {
  final ConversationsRepositoryAbstraction repository;

  const ListenPresenceUseCase({required this.repository});

  Future<Either<Failure, Stream<Either<Failure, Map<String, dynamic>>>>> call({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repository.listenPresence(userId: userId, cancelToken: cancelToken);
  }
}
