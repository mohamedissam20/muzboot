import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';

import '../repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';

class SendResetPasswordEmailUseCase {
  final EmailCheckAndSendVerificationRepositoryAbstraction repoAbstraction;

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
