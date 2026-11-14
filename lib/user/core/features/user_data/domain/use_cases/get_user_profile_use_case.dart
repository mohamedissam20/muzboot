import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

import '../repository_abstraction/get_user_data_repository_abstraction.dart';

class GetUserProfileUseCase {
  final GetUserDataRepositoryAbstraction repositoryAbstraction;

  GetUserProfileUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, UserEntity>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getUserProfile(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
