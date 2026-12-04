import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class PaymentPinRepositoryAbstraction {
  Future<Either<Failure, Unit>> setPin({
    required String pin,
    required String userId,
    required CancelToken cancelToken,
  });
}
