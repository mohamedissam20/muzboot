import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

abstract class DeleteFakeImageRepoAbstraction {
  Future<Either<Failure, Unit>> deleteFakeImage({
    required String accessToken,
    required String fullPath,
    required CancelToken cancelToken,
  });
}

