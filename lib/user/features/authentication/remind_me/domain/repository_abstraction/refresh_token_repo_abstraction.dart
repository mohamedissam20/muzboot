import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_entity.dart';

abstract class RefreshTokenRepoAbstraction {
  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}
