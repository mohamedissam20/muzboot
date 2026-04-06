import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class DeleteAuthAccountRepoAbstraction {
  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}

