import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../core/failures/failure.dart';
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
