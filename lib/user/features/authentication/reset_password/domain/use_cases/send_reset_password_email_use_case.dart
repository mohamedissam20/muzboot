import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:shopping/user/core/failures/failure.dart';

import '../repository_abstraction/reset_password_repository_abstraction.dart';

class SendResetPasswordEmailUseCase {
  final ResetPasswordRepositoryAbstraction resetPasswordRepositoryAbstraction;

  SendResetPasswordEmailUseCase({
    required this.resetPasswordRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required String email,
    required CancelToken cancelToken,
  }) {
    return resetPasswordRepositoryAbstraction.sendResetPasswordEmail(
      email: email,
      cancelToken: cancelToken,
    );
  }
}
