import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';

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
