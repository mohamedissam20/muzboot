import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_reset_password_email/domain/repository_abstraction/send_reset_password_email_repo_abstraction.dart';

class SendResetPasswordEmailUseCase {
  final SendResetPasswordEmailRepoAbstraction repoAbstraction;

  SendResetPasswordEmailUseCase({required this.repoAbstraction});

  Future<Either<Failure, Unit>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.sendResetPasswordEmail(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
