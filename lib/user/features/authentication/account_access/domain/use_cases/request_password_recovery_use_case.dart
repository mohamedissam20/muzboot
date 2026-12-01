import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:email_validator/email_validator.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/bad_response/bad_response_failures.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class RequestPasswordRecoveryUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  RequestPasswordRecoveryUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, VerificationChallengeEntity>> call({
    required String email,
    required CancelToken cancelToken,
  }) async {
    final String normalizedEmail = email.trim().toLowerCase();
    if (!EmailValidator.validate(normalizedEmail)) {
      return Left(
        InvalidArgumentFailure(
          message: 'Enter a valid email address',
          rawError: ArgumentError.value(email, 'email'),
          stackTrace: StackTrace.current,
        ),
      );
    }

    final Either<Failure, Unit> requestResult =
        await accountAccessRepositoryAbstraction.requestPasswordRecovery(
          email: normalizedEmail,
          cancelToken: cancelToken,
        );
    if (requestResult.isLeft()) {
      return Left(
        requestResult.swap().getOrElse(
          () => throw StateError('Expected password-recovery failure'),
        ),
      );
    }

    return Right(
      VerificationChallengeEntity(
        recipient: normalizedEmail,
        purpose: VerificationPurpose.passwordRecovery,
        countryCode: null,
        countryKey: null,
      ),
    );
  }
}
