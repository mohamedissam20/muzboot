import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure.dart';

abstract class RefreshTokenDataRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> refreshToken({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}