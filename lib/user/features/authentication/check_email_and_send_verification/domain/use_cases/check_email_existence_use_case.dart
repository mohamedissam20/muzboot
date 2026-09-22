import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../core/failures/failure.dart';
import '../repository_abstraction/email_check_and_send_verification_repository_abstraction.dart';

class CheckEmailExistenceUseCase {
  final EmailCheckAndSendVerificationRepositoryAbstraction repoAbstraction;

  CheckEmailExistenceUseCase({required this.repoAbstraction});

  Future<Either<Failure, bool>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.checkEmailExistence(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
