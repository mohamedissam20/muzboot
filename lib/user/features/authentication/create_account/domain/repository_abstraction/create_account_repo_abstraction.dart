import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/features/get_user_data/domain/emtities/user_entity.dart';

abstract class CreateAccountRepoAbstraction {
  Future<Either<Failure, LoginOrSignUpResultEntity>> createAccount({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  });
}
