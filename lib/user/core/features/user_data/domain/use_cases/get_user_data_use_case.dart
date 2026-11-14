import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';

import '../repository_abstraction/get_user_data_repository_abstraction.dart';

class GetUserDataUseCase {
  final GetUserDataRepositoryAbstraction repositoryAbstraction;

  GetUserDataUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, UserDataEntity>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getUserData(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
