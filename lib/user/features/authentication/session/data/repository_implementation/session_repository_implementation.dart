import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/session/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session/domain/repository_abstraction/session_repository_abstraction.dart';

class SessionRepositoryImplementation implements SessionRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;

  SessionRepositoryImplementation({required this.localDataSourceAbstraction});

  @override
  Future<Either<Failure, Unit>> persistPreference({
    required bool rememberMe,
    required String refreshToken,
    String? accessToken,
  }) async {
    final Either<Failure, Unit> refreshTokenResult;
    try {
      refreshTokenResult = await localDataSourceAbstraction.saveRefreshToken(
        refreshToken: refreshToken,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (refreshTokenResult.isLeft()) {
      final Failure failure = refreshTokenResult.swap().getOrElse(
        () => throw StateError('Expected a refresh-token storage failure'),
      );
      return Left(failure);
    }

    final Either<Failure, Unit> rememberMeResult;
    try {
      rememberMeResult = await localDataSourceAbstraction.setWasRememberMe(
        wasRememberMe: rememberMe,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(
        () => throw StateError('Expected a Remember Me preference failure'),
      );
      return Left(failure);
    }

    final Either<Failure, Unit> sessionMarkerResult;
    try {
      sessionMarkerResult = await localDataSourceAbstraction.setSessionLoggedIn(
        isLoggedIn: true,
      );
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }
    if (sessionMarkerResult.isLeft()) {
      final Failure failure = sessionMarkerResult.swap().getOrElse(
        () => throw StateError('Expected a session-marker storage failure'),
      );
      return Left(failure);
    }

    if (accessToken != null) {
      AppConstants.accessToken = accessToken;
      AppConstants.refreshToken = refreshToken;
    }

    return const Right(unit);
  }
}
