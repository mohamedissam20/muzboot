import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/features/get_user_data/domain/emtities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';

class CreateAccountUseCase {
  final CreateAccountRepoAbstraction repoAbstraction;

  CreateAccountUseCase({required this.repoAbstraction});

  Future<Either<Failure, LoginOrSignUpResultEntity>> call({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.createAccount(
      user: user,
      password: password,
      image: image,
      cancelToken: cancelToken,
    );
  }
}
