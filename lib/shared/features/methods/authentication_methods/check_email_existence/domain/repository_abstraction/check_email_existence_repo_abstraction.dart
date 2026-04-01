import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class CheckEmailExistenceRepoAbstraction {
  Future<Either<Failure, bool>> checkEmailExistence({
    required String email,
    required CancelToken cancelToken,
  });
}

