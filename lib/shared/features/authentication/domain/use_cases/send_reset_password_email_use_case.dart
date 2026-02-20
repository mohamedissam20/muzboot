import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/features/authentication/domain/repository_abstraction/authentication_repo_abstraction.dart';

class SendResetPasswordEmailUseCase {
  final AuthenticationRepoAbstraction repoAbstraction;
  const SendResetPasswordEmailUseCase({required this.repoAbstraction});

  Future<Either<Failure,Unit>> call({required String email,required CancelToken cancelToken})=> repoAbstraction.sendResetPasswordEmail(email: email, cancelToken: cancelToken);
}