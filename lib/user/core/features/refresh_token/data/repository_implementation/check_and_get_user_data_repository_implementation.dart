import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_token/domain/repository_abstraction/check_and_get_user_data_repository_abstraction.dart';

import '../../../../failures/failure.dart';
import '../../domain/entity/refresh_token_result_entity.dart';
import '../model/refresh_token_result_model.dart';

class RefreshTokenDataRepositoryImplementation
    extends RefreshTokenDataRepositoryAbstraction {
  final RefreshTokenDataRemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokenDataRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = <String, dynamic>{
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
    };

    final Either<Failure, Response> result;
    try {
      result = await remoteDataSourceAbstraction.refreshToken(
        data: data,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (result.isLeft()) {
      return Left(
        result.swap().getOrElse(
          () => throw StateError('Expected a refresh-token response failure'),
        ),
      );
    }

    final Response response = result.getOrElse(
      () => throw StateError('Expected a refresh-token response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException(
          'The refresh-token service returned a non-object response',
        );
      }

      final Map<String, dynamic> data = Map<String, dynamic>.from(responseData);
      final Object? accessToken =
          data[RefreshTokenResultModel.accessTokenEndPoint];
      final Object? userId = data[RefreshTokenResultModel.userIdEndPoint];
      final Object? rotatedRefreshToken =
          data[RefreshTokenResultModel.refreshTokenEndPoint];
      if (accessToken is! String ||
          accessToken.trim().isEmpty ||
          userId is! String ||
          userId.trim().isEmpty ||
          (rotatedRefreshToken != null && rotatedRefreshToken is! String)) {
        throw const FormatException(
          'The refresh-token service returned invalid session values',
        );
      }

      return Right(RefreshTokenResultModel.fromJson(data).toEntity());
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(
        InvalidResponseFailure(
          message: 'The refresh-token service returned invalid session data',
          rawError: error,
          stackTrace: stackTrace,
        ),
      );
    }
  }
}
