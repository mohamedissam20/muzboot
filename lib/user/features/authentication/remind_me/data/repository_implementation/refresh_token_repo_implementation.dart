import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/remind_me/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/remind_me/data/models/refresh_token_result_model.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/repository_abstraction/refresh_token_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/entities/refresh_token_result_entity.dart';

class RefreshTokenRepoImplementation implements RefreshTokenRepoAbstraction {
  final RefreshTokenRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokenRepoImplementation({required this.remoteDataSourceAbstraction});

  @override
  Future<Either<AppError, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
    };

    final Either<AppError, Response> result = await remoteDataSourceAbstraction
        .refreshToken(data: data, cancelToken: cancelToken);

    return result.fold(
      (AppError failure) => Left(failure),
      (Response response) =>
          Right(RefreshTokenResultModel.fromJson(response.data).toEntity()),
    );
  }
}
