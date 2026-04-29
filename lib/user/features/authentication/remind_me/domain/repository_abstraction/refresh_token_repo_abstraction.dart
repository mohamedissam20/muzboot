import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/remind_me/domain/entities/refresh_token_result_entity.dart';

abstract class RefreshTokenRepoAbstraction {
  Future<Either<AppError, RefreshTokenResultEntity>> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}
