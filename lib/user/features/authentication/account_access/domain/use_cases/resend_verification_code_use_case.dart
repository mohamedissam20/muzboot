import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/features/authentication/account_access/domain/entities/account_access_entities.dart';
import 'package:shopping/user/features/authentication/account_access/domain/repository_abstraction/account_access_repository_abstraction.dart';

class ResendVerificationCodeUseCase {
  final AccountAccessRepositoryAbstraction accountAccessRepositoryAbstraction;

  ResendVerificationCodeUseCase({
    required this.accountAccessRepositoryAbstraction,
  });

  Future<Either<Failure, Unit>> call({
    required VerificationChallengeEntity challenge,
    required CancelToken cancelToken,
  }) => accountAccessRepositoryAbstraction.resendCode(
    challenge: challenge,
    cancelToken: cancelToken,
  );
}
