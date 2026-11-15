import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/login_or_sign_up_result_entity.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/register_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/repository_abstraction/session_repository_abstraction.dart';

class LoginUseCase {
  final RegisterRepositoryAbstraction registerRepositoryAbstraction;
  final GetUserDataRepositoryAbstraction getUserDataRepositoryAbstraction;
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;

  LoginUseCase({
    required this.registerRepositoryAbstraction,
    required this.getUserDataRepositoryAbstraction,
    required this.sessionManagementRepositoryAbstraction,
  });

  Future<Either<Failure, UserDataEntity>> call({
    required String email,
    required String password,
    required bool rememberMe,
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, LoginOrSignUpResultEntity> loginResult;
    loginResult = await registerRepositoryAbstraction.loginWithEmailAndPassword(
      email: email,
      password: password,
      cancelToken: cancelToken,
    );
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
    userDataResult = await getUserDataRepositoryAbstraction.getUserData(
      accessToken: authenticatedUser.accessToken,
      userId: authenticatedUser.createdId,
      cancelToken: cancelToken,
    );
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
    sessionResult = await sessionManagementRepositoryAbstraction.persistSession(
      rememberMe: rememberMe,
      refreshToken: authenticatedUser.refreshToken,
      accessToken: authenticatedUser.accessToken,
    );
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
