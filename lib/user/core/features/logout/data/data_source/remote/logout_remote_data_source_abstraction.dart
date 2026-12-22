import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class LogoutRemoteDataSourceAbstraction {
  Future<Either<Failure, Unit>> logout({required CancelToken cancelToken});
}
