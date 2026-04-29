import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/features/authentication/remind_me/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/entities/refresh_token_result_entity.dart';
import 'package:shopping/user/features/authentication/remind_me/data/models/refresh_token_result_model.dart';

class RefreshTokenRepoImplementation implements RefreshTokenRepoAbstraction {
  final RefreshTokenRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokenRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final result = await remoteDataSourceAbstraction
          .refreshToken(refreshToken: refreshToken, cancelToken: cancelToken);
    return result.fold(
      (error) => Left(error),
      (result) => Right(RefreshTokenResultEntity(
          accessToken: result.accessToken,
          userId: result.userId,
        ),),
    );
  }
}
