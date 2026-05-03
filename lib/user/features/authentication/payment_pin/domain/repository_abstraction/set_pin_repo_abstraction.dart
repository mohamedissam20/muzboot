import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

abstract class SetPinRepoAbstraction {
  Future<Either<Failure, Unit>> setPin({
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  });
}
