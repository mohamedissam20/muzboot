import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LikeAndDislikeRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> like({
    required String userId,
    required Map<String, dynamic> data,
    required String itemId,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Response>> unlike({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
