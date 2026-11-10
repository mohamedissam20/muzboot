import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

abstract class RemoteDataSourceAbstraction {
  Future<Either<Failure, Response>> createAccount({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> deleteDocumentUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, String>> uploadUserImage({
    required String fullPath,
    required File image,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> deleteUserImage({
    required String fullPath,
    required String accessToken,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Response>> deleteAuthAccount({
    required String accessToken,
    required CancelToken cancelToken,
  });
}
