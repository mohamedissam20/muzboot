import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';

class RefreshTokenUseCase {
  final RefreshTokenRepoAbstraction repoAbstraction;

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
