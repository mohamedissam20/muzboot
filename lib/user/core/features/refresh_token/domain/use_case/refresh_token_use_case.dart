import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/check_and_get_user_data_repository_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/entity/refresh_token_result_entity.dart';

class RefreshTokenUseCase {
  final RefreshTokenDataRepositoryAbstraction repoAbstraction;

  RefreshTokenUseCase({required this.repoAbstraction});

  Future<Either<Failure, RefreshTokenResultEntity>> call({
    required String refreshToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.refreshToken(
      refreshToken: refreshToken,
      cancelToken: cancelToken,
    );
  }
}
