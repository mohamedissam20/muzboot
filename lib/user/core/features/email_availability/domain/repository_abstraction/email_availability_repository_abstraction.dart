import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class EmailAvailabilityRepositoryAbstraction {
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  });
}
