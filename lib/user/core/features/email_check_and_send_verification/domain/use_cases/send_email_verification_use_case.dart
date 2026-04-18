import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';

import '../repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';

class SendEmailVerificationUseCase {
  final EmailCheckAndSendVerificationRepositoryAbstraction repoAbstraction;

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
