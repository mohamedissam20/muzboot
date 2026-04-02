import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/send_email_verification/domain/repository_abstraction/send_email_verification_repo_abstraction.dart';

class SendEmailVerificationUseCase {
  final SendEmailVerificationRepoAbstraction repoAbstraction;

  SendEmailVerificationUseCase({required this.repoAbstraction});

  Future<Either<Failure, String>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.sendEmailVerification(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
