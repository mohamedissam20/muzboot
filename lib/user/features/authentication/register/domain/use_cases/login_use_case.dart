import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/session_repository_abstraction.dart';

class LoginUseCase {
  final RegisterRepositoryAbstraction repositoryAbstraction;
  final GetUserDataRepositoryAbstraction getUserDataRepositoryAbstraction;
  final SessionRepositoryAbstraction sessionRepositoryAbstraction;

  LoginUseCase({
    required this.repositoryAbstraction,
    required this.getUserDataRepositoryAbstraction,
    required this.sessionRepositoryAbstraction,
  });

  Future<Either<Failure, UserDataEntity>> call({
    required String email,
    required String password,
    required bool rememberMe,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultEntity> loginResult;
    try {
      loginResult = await repositoryAbstraction.loginWithEmailAndPassword(
        email: email,
        password: password,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (loginResult.isLeft()) {
      final Failure failure = loginResult.swap().getOrElse(
        () => throw StateError('Expected an authentication failure'),
      );
      return Left(failure);
    }
    if (cancelToken.isCancelled) return Left(cancelledLoginFailure());

    final LoginOrSignUpResultEntity authenticatedUser = loginResult.getOrElse(
      () => throw StateError('Expected authentication data'),
    );
    final Either<Failure, UserDataEntity> userDataResult;
    try {
      userDataResult = await getUserDataRepositoryAbstraction.getUserData(
        accessToken: authenticatedUser.accessToken,
        userId: authenticatedUser.createdId,
        cancelToken: cancelToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (cancelToken.isCancelled) return Left(cancelledLoginFailure());
    if (userDataResult.isLeft()) {
      final Failure failure = userDataResult.swap().getOrElse(
        () => throw StateError('Expected account data loading failure'),
      );
      return Left(failure);
    }

    final UserDataEntity userData = userDataResult.getOrElse(
      () => throw StateError('Expected account data'),
    );
    final Either<Failure, Unit> sessionResult;
    try {
      sessionResult = await sessionRepositoryAbstraction.persistPreference(
        rememberMe: rememberMe,
        refreshToken: authenticatedUser.refreshToken,
        accessToken: authenticatedUser.accessToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(
        () => throw StateError('Expected login-session persistence failure'),
      );
      return Left(failure);
    }

    return Right(userData);
  }

  CancelledRequestFailure cancelledLoginFailure() {
    return CancelledRequestFailure(
      rawError: StateError('Login was cancelled before session persistence'),
      stackTrace: StackTrace.current,
    );
  }
}
