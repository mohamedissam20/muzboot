import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'dart:io';

import 'package:dio/dio.dart';

abstract class CreateAccountRemoteDataSourceAbstraction {
  Future<Either<AppError, Response>> createAccount({
    required Map<String, dynamic> data,
    required File? image,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, Response>> createDocumentUser({
    required String accessToken,
    required String userId,
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  });
}
