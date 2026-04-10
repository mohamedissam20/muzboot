import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user_entity.dart';

class GetUserUseCase {
  final GetUserDataRepositoryAbstraction repoAbstraction;

  GetUserUseCase({required this.repoAbstraction});

  Future<Either<Failure, UserEntity>> call({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getUser(
      userId: userId,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
