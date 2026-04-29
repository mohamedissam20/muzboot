import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';

abstract class SetPinRepoAbstraction {
  Future<Either<AppError, Unit>> setPin({
    required String? pin,
    required String userId,
    required CancelToken cancelToken,
  });
}
