import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';
import 'package:shopping/user/features/conversations/domain/entities/chat_screen_entity.dart';

import '../../../../core/failures/failure.dart';

class ListenUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;
  const ListenUseCase({required this.repositoryAbstraction});
  Future<Either<Failure, Stream<Map<String, ChatScreenEntity>>>> call({
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.listen(userId: userId, cancelToken: cancelToken);
  }
}