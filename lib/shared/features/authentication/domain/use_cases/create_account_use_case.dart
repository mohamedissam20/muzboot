import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../../../../../user/core/shared_entities_and_models/user/user/user_entity.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';


class CreateAccountUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  CreateAccountUseCase({required this.repoAbstraction});

  Future<Either<Failure,LoginOrSignUpResultEntity>> call({required UserEntity user,required String password,required File? image, required CancelToken cancelToken,})=> repoAbstraction.createAccount(user: user,password: password,image: image,cancelToken: cancelToken);
}