import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/conversations/domain/repository_abstraction/conversations_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';
import '../../../../core/services/remote/sse_service/firebase_streaming_mapper.dart';

class ListenUseCase {
  final ConversationsRepositoryAbstraction repositoryAbstraction;
  const ListenUseCase({required this.repositoryAbstraction});
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> call({required String userId, required CancelToken cancelToken}) => repositoryAbstraction.listen(userId: userId, cancelToken: cancelToken);
}