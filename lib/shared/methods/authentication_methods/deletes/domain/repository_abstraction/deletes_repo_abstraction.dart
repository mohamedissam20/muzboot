import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class DeletesRepoAbstraction {
  Future<Either<Failure, Unit>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteDocument({
    required String accessToken,
    required String documentPath,
    required CancelToken cancelToken,
  });
}
