import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/entities/session_refresh_result_entity.dart';

abstract class RefreshTokensRepositoryAbstraction {
  Future<Either<Failure, SessionRefreshResultEntity>> refreshSession({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}
