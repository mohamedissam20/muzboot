import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/shared/components/methods/authentication_methods/refresh_token/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

class RefreshTokenRepoImplementation implements RefreshTokenRepoAbstraction {
  final RefreshTokenRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokenRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    try {
      final RefreshTokenResultModel result = await remoteDataSourceAbstraction
          .refreshToken(refreshToken: refreshToken, cancelToken: cancelToken);

      return Right(
        RefreshTokenResultEntity(
          accessToken: result.accessToken,
          userId: result.userId,
        ),
      );
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
