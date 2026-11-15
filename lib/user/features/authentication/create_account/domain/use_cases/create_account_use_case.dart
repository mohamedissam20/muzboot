import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/create_account_repo_abstraction.dart';
import 'package:shopping/user/features/authentication/create_account/domain/repository_abstraction/session_repository_abstraction.dart';

import '../entities/create_account_result_entity.dart';

class CreateAccountUseCase {
  final CreateAccountRepositoryAbstraction repositoryAbstraction;
  final SessionRepositoryAbstraction sessionRepositoryAbstraction;

  CreateAccountUseCase({
    required this.repositoryAbstraction,
    required this.sessionRepositoryAbstraction,
  });

  Future<Either<Failure, CreateAccountResultEntity>> call({
    required UserEntity user,
    required String password,
    required File? image,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, CreateAccountResultEntity> createAccountResult;
    try {
      createAccountResult = await repositoryAbstraction.createAccount(
        user: user,
        password: password,
        image: image,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (cancelToken.isCancelled) {
      return Left(cancelledAccountCreationFailure());
    }
    if (createAccountResult.isLeft()) {
      final Failure failure = createAccountResult.swap().getOrElse(
        () => throw StateError('Expected an account-creation failure'),
      );
      return Left(failure);
    }

    final CreateAccountResultEntity createdAccount = createAccountResult
        .getOrElse(() => throw StateError('Expected created account data'));
    final Either<Failure, Unit> sessionResult;
    try {
      sessionResult = await sessionRepositoryAbstraction.persistPreference(
        rememberMe: false,
        refreshToken: createdAccount.refreshToken,
        accessToken: createdAccount.accessToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected a session-persistence failure'),
      );
      return Left(failure);
    }

    return Right(createdAccount);
  }

  CancelledRequestFailure cancelledAccountCreationFailure() {
    return CancelledRequestFailure(
      rawError: StateError(
        'Account creation was cancelled before session persistence',
      ),
      stackTrace: StackTrace.current,
    );
  }
}
