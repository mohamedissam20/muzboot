import 'package:dartz/dartz.dart';
import 'package:shopping/user/features/chat/domain/repository_abstraction/chat_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';
import '../../../../core/services/remote/sse_service/firebase_streaming_mapper.dart';

class ListenUseCase {
  final ChatRepositoryAbstraction repositoryAbstraction;
  const ListenUseCase({required this.repositoryAbstraction});
  Future<Either<Failure, Stream<FirebaseStreamEvent>>> call()=> repositoryAbstraction.listen();
}