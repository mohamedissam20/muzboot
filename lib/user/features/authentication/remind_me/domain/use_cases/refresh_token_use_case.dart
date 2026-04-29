import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/entities/refresh_token_result_entity.dart';

class RefreshTokenUseCase {
  final RefreshTokenRepoAbstraction repoAbstraction;

  RefreshTokenUseCase({required this.repoAbstraction});

  Future<Either<AppError, RefreshTokenResultEntity>> call({
    required String refreshToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.refreshToken(
      refreshToken: refreshToken,
      cancelToken: cancelToken,
    );
  }
}
