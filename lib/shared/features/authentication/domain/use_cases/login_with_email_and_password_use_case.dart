import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/login_or_sign_up/login_or_sign_up_result_entity.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';

class LoginWithEmailAndPasswordUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  LoginWithEmailAndPasswordUseCase({required this.repoAbstraction});

  Future<Either<Failure,LoginOrSignUpResultEntity>> call({required String email,required String password, required CancelToken cancelToken,})=> repoAbstraction.loginWithEmailAndPassword(email: email,password: password,cancelToken: cancelToken);
}