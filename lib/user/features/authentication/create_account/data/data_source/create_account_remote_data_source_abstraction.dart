import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'dart:io';

import 'package:dio/dio.dart';

abstract class CreateAccountRemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required File? image,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}
