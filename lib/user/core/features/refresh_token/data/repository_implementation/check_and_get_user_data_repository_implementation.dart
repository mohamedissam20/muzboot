import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/check_and_get_user_data_repository_abstraction.dart';

import '../../../../failures/failure.dart';
import '../../domain/entity/refresh_token_result_entity.dart';
import '../model/refresh_token_result_model.dart';

class RefreshTokenDataRepositoryImplementation extends RefreshTokenDataRepositoryAbstraction {
  final RefreshTokenDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokenDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
    };

    final Either<Failure, Response> result = await remoteDataSourceAbstraction
        .refreshToken(data: data, cancelToken: cancelToken);

    return result.fold(
          (Failure failure) => Left(failure),
          (Response response) =>
          Right(RefreshTokenResultModel.fromJson(response.data).toEntity()),
    );
  }
}