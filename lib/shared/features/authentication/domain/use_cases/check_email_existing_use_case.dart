import 'package:dartz/dartz.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';
import 'package:dio/dio.dart';

class CheckEmailExistingUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  CheckEmailExistingUseCase({required this.repoAbstraction});

  Future<Either<Failure,bool>> call({required String email, required CancelToken cancelToken,})=> repoAbstraction.checkEmailExistence(email: email,cancelToken: cancelToken);
}