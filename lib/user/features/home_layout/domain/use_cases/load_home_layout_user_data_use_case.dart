import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/home_layout/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/home_layout/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/home_layout/domain/use_cases/refresh_current_session_use_case.dart';
import 'package:shopping/user/core/features/refresh_tokens/domain/entities/session_refresh_result_entity.dart';

class LoadHomeLayoutUserDataUseCase {
  final SessionManagementRepositoryAbstraction
  sessionManagementRepositoryAbstraction;
  final RefreshCurrentSessionUseCase refreshCurrentSessionUseCase;
  final GetUserDataRepositoryAbstraction getUserDataRepositoryAbstraction;

  LoadHomeLayoutUserDataUseCase({
    required this.sessionManagementRepositoryAbstraction,
    required this.refreshCurrentSessionUseCase,
    required this.getUserDataRepositoryAbstraction,
  });

  Future<Either<Failure, UserDataEntity?>> call({
    required CancelToken cancelToken,
  }) async {
    final Either<Failure, SessionStatusEntity> sessionStatusResult;
    sessionStatusResult = await sessionManagementRepositoryAbstraction
        .getSessionStatus();
    if (sessionStatusResult.isLeft()) {
      return Left(
        sessionStatusResult.swap().getOrElse(
          () => throw StateError('Expected a session-status failure'),
        ),
      );
    }
    final SessionStatusEntity sessionStatus = sessionStatusResult.getOrElse(
      () => throw StateError('Expected a session status'),
    );
    if (!sessionStatus.isLoggedIn) return const Right(null);

    final Either<Failure, SessionRefreshResultEntity> refreshResult;
    refreshResult = await refreshCurrentSessionUseCase.call(
      cancelToken: cancelToken,
    );
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Home session refresh was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (refreshResult.isLeft()) {
      return Left(
        refreshResult.swap().getOrElse(
          () => throw StateError('Expected a session-refresh failure'),
        ),
      );
    }
    final SessionRefreshResultEntity refreshedSession = refreshResult.getOrElse(
      () => throw StateError('Expected refreshed session data'),
    );

    final Either<Failure, UserDataEntity> userDataResult;
    userDataResult = await getUserDataRepositoryAbstraction.getUserData(
      userId: refreshedSession.userId,
      accessToken: refreshedSession.accessToken,
      cancelToken: cancelToken,
    );
    if (cancelToken.isCancelled) {
      return Left(
        CancelledRequestFailure(
          rawError: StateError('Home account data loading was cancelled'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    if (userDataResult.isLeft()) {
      return Left(
        userDataResult.swap().getOrElse(
          () => throw StateError('Expected account-data loading failure'),
        ),
      );
    }
    return Right(
      userDataResult.getOrElse(() => throw StateError('Expected account data')),
    );
  }
}
