import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/emtities/user_entity.dart';

import '../repository_abstraction/get_user_data_repository_abstraction.dart';

class GetUserUseCase {
  final GetUserDataRepositoryAbstraction repoAbstraction;

  GetUserUseCase({required this.repoAbstraction});

  Future<Either<AppError, UserEntity>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getUser(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
