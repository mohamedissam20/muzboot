import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class SignUpWithEmailUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  SignUpWithEmailUseCase({required this.accountAccessRepositoryAbstraction});

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String email,
    required String password,
    required CancelToken cancelToken,
  }) {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail)) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Enter a valid email address',
            rawError: ArgumentError.value(email, 'email'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }
    if (password.length < 8) {
      return Future.value(
        Left(
          InvalidArgumentFailure(
            message: 'Use a password with at least 8 characters',
            rawError: ArgumentError('Password was shorter than 8 characters'),
            stackTrace: StackTrace.current,
          ),
        ),
      );
    }

    return accountAccessRepositoryAbstraction.signUpWithEmail(
      email: normalizedEmail,
      password: password,
      cancelToken: cancelToken,
    );
  }
}
