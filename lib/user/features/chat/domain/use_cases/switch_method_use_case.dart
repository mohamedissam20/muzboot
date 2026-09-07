import 'package:dartz/dartz.dart';
import 'package:shopping/user/features/chat/domain/repository_abstraction/chat_repository_abstraction.dart';

import '../../../../core/failures/failure.dart';

class SwitchMethodUseCase {
  final ChatRepositoryAbstraction repositoryAbstraction;
  const SwitchMethodUseCase({required this.repositoryAbstraction});
  Future<Either<Failure, Unit>> call({required Map<String,dynamic> data}) => repositoryAbstraction.switchMethod(data: data);
}