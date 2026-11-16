import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/models/session_refresh_result_model.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/repository_abstraction/refresh_tokens_repository_abstraction.dart';

class RefreshTokensRepositoryImplementation
    implements RefreshTokensRepositoryAbstraction {
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  RefreshTokensRepositoryImplementation({
    required this.remoteDataSourceAbstraction,
  });

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, Response> responseResult =
        await remoteDataSourceAbstraction.refreshSession(
          data: <String, dynamic>{
            'grant_type': 'refresh_token',
            'refresh_token': refreshToken,
          },
          cancelToken: cancelToken,
        );
    if (responseResult.isLeft()) {
      return Left(
        responseResult.swap().getOrElse(
          () => throw StateError('Expected a refresh-session response failure'),
        ),
      );
    }

    final Response response = responseResult.getOrElse(
      () => throw StateError('Expected a refresh-session response'),
    );
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException(
          'The refresh-token service returned a non-object response',
        );
      }
      return Right(
        SessionRefreshResultModel.fromJson(
          Map<String, dynamic>.from(responseData),
        ).toEntity(),
      );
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
