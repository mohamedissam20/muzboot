import 'package:dartz/dartz.dart';
import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';
import 'package:dio/dio.dart';

class SendEmailVerificationUseCase{
  final AuthenticationRepoAbstraction repoAbstraction;

  SendEmailVerificationUseCase({required this.repoAbstraction});

  Future<Either<Failure,String>> call({required String email, required CancelToken cancelToken,})=> repoAbstraction.sendEmailVerification(email: email,cancelToken: cancelToken);
}