import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/entities/user_data_entity.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/repository_abstraction/get_user_data_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/remember_me/domain/repository_abstraction/session_management_repository_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';

class LoadRememberedAccountUseCase {
  final SessionManagementRepositoryAbstraction sessionManagementRepositoryAbstraction;
  final GetUserDataRepositoryAbstraction getUserDataRepositoryAbstraction;

  LoadRememberedAccountUseCase({required this.sessionManagementRepositoryAbstraction, required this.getUserDataRepositoryAbstraction});

  Future<Either<Failure, UserDataEntity>> call({required CancelToken cancelToken}) async {
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(rawError: StateError('Remembered-account loading was cancelled'), stackTrace: StackTrace.current));
    }
    final Either<Failure, SessionRefreshResultEntity> refreshResult;
    refreshResult = await sessionManagementRepositoryAbstraction.refreshRememberedSession(cancelToken: cancelToken);
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(rawError: StateError('Remembered account refresh was cancelled'), stackTrace: StackTrace.current));
    }
    if (refreshResult.isLeft()) {
      return Left(refreshResult.swap().getOrElse(() => throw StateError('Expected a refresh-session failure')));
    }
    final SessionRefreshResultEntity refreshedSession = refreshResult.getOrElse(() => throw StateError('Expected refreshed session data'));

    final Either<Failure, UserDataEntity> userDataResult;
    userDataResult = await getUserDataRepositoryAbstraction.getUserData(userId: refreshedSession.userId, accessToken: refreshedSession.accessToken, cancelToken: cancelToken);
    if (cancelToken.isCancelled) {
      return Left(CancelledRequestFailure(rawError: StateError('Remembered account loading was cancelled'), stackTrace: StackTrace.current));
    }
    if (userDataResult.isLeft()) {
      return Left(userDataResult.swap().getOrElse(() => throw StateError('Expected account data loading failure')));
    }
    return Right(userDataResult.getOrElse(() => throw StateError('Expected account data')));
  }
}
