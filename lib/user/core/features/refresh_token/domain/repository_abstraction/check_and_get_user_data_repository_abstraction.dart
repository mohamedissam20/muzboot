import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure.dart';
import '../entity/refresh_token_result_entity.dart';

abstract class RefreshTokenDataRepositoryAbstraction {

  Future<Either<Failure, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}