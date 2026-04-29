import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'dart:io';

import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/register/data/models/login_or_sign_up_result_model.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';

abstract class CreateAccountRemoteDataSourceAbstraction {
  Future<Either<AppError, LoginOrSignUpResultModel>> createAccount({
    required UserModel user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  });
}
