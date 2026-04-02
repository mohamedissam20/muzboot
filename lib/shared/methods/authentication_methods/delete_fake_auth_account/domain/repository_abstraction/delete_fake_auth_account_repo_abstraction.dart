import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class DeleteFakeAuthAccountRepoAbstraction {
  Future<Either<Failure, Unit>> deleteFakeAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}

