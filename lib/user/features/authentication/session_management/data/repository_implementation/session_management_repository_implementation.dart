import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/bad_response/auth_failures/auth_failures.dart';
import 'package:shopping/user/core/failures/network_failures/network_failures.dart';
import 'package:shopping/user/core/utils/app_constants.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/remote/remote_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/session_management/data/models/session_refresh_result_model.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/invalid_session_cleanup_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/remove_saved_account_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_logout_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_refresh_result_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/entities/session_status_entity.dart';
import 'package:shopping/user/features/authentication/session_management/domain/repository_abstraction/session_management_repository_abstraction.dart';

class SessionManagementRepositoryImplementation implements SessionManagementRepositoryAbstraction {
  final LocalDataSourceAbstraction localDataSourceAbstraction;
  final RemoteDataSourceAbstraction remoteDataSourceAbstraction;

  SessionManagementRepositoryImplementation({required this.localDataSourceAbstraction, required this.remoteDataSourceAbstraction});

  @override
  Future<Either<Failure, Unit>> persistSession({required bool rememberMe, required String refreshToken, required String accessToken}) async {
    final Either<Failure, Unit> refreshTokenResult = await localDataSourceAbstraction.saveRefreshToken(refreshToken: refreshToken);
    if (refreshTokenResult.isLeft()) {
      final Failure failure = refreshTokenResult.swap().getOrElse(() => throw StateError('Expected a refresh-token storage failure'));
      return Left(failure);
    }

    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.setWasRememberMe(wasRememberMe: rememberMe);
    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure'));
      return Left(failure);
    }

    final Either<Failure, Unit> sessionMarkerResult = await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: true);
    if (sessionMarkerResult.isLeft()) {
      final Failure failure = sessionMarkerResult.swap().getOrElse(() => throw StateError('Expected a session-marker storage failure'));
      return Left(failure);
    }

    AppConstants.accessToken = accessToken;
    AppConstants.refreshToken = refreshToken;
    return const Right(unit);
  }

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshSession({required String refreshToken, required CancelToken cancelToken}) async {
    final Either<Failure, Response> responseResult = await remoteDataSourceAbstraction.refreshSession(data: <String, dynamic>{'grant_type': 'refresh_token', 'refresh_token': refreshToken}, cancelToken: cancelToken);
    if (responseResult.isLeft()) {
      final Failure failure = responseResult.swap().getOrElse(() => throw StateError('Expected a refresh-session response failure'));
      return Left(failure);
    }

    final Response response = responseResult.getOrElse(() => throw StateError('Expected a refresh-session response'));
    final SessionRefreshResultEntity refreshedSession;
    try {
      final Object? responseData = response.data;
      if (responseData is! Map) {
        throw const FormatException('The refresh-token service returned a non-object response');
      }
      refreshedSession = SessionRefreshResultModel.fromJson(Map<String, dynamic>.from(responseData)).toEntity();
    } on Failure catch (failure, stackTrace) {
      return Left(FailureMapper.fromObject(failure, stackTrace));
    } catch (error, stackTrace) {
      return Left(InvalidResponseFailure(message: 'The refresh-token service returned invalid session data', rawError: error, stackTrace: stackTrace));
    }

    final String nextRefreshToken = refreshedSession.refreshToken ?? refreshToken;
    if (refreshedSession.refreshToken != null) {
      final Either<Failure, Unit> saveRefreshTokenResult = await localDataSourceAbstraction.saveRefreshToken(refreshToken: nextRefreshToken);
      if (saveRefreshTokenResult.isLeft()) {
        final Failure failure = saveRefreshTokenResult.swap().getOrElse(() => throw StateError('Expected a rotated-token storage failure'));
        return Left(failure);
      }
    }

    AppConstants.accessToken = refreshedSession.accessToken;
    AppConstants.refreshToken = nextRefreshToken;
    return Right(SessionRefreshResultEntity(accessToken: refreshedSession.accessToken, userId: refreshedSession.userId, refreshToken: refreshedSession.refreshToken));
  }

  @override
  Future<Either<Failure, SessionRefreshResultEntity>> refreshCurrentSession({required CancelToken cancelToken}) async {
    final Either<Failure, String> refreshTokenResult = await localDataSourceAbstraction.getSavedRefreshToken();
    if (refreshTokenResult.isLeft()) {
      final Failure failure = refreshTokenResult.swap().getOrElse(() => throw StateError('Expected a saved refresh-token failure'));
      if (failure is CacheKeyNotFoundFailure) {
        return Left(SessionExpiredFailure(rawError: failure, stackTrace: failure.stackTrace));
      }
      return Left(failure);
    }

    final String refreshToken = refreshTokenResult.getOrElse(() => throw StateError('Expected a saved refresh token'));
    if (refreshToken.trim().isEmpty) {
      return Left(SessionExpiredFailure(rawError: StateError('The saved refresh token is empty'), stackTrace: StackTrace.current));
    }

    return refreshSession(refreshToken: refreshToken, cancelToken: cancelToken);
  }

  @override
  Future<Either<Failure, String>> getSavedRefreshToken() async {
    return localDataSourceAbstraction.getSavedRefreshToken();
  }

  @override
  Future<Either<Failure, SessionStatusEntity>> getSessionStatus() async {
    final Either<Failure, bool> loggedInResult = localDataSourceAbstraction.getSessionLoggedIn();
    if (loggedInResult.isLeft()) {
      final Failure failure = loggedInResult.swap().getOrElse(() => throw StateError('Expected a logged-in status failure'));
      return Left(failure);
    }

    return Right(SessionStatusEntity(isLoggedIn: loggedInResult.getOrElse(() => false)));
  }

  @override
  Future<Either<Failure, bool>> getWasRememberMe() async {
    return localDataSourceAbstraction.getWasRememberMe();
  }

  @override
  Future<Either<Failure, Unit>> activateSavedAccount() async {
    return localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: true);
  }

  @override
  Future<Either<Failure, Unit>> prepareForAnotherAccount() async {
    final Either<Failure, bool> rememberMeResult = localDataSourceAbstraction.getWasRememberMe();
    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me status failure'));
      return Left(failure);
    }

    final bool wasRememberMe = rememberMeResult.getOrElse(() => false);
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(() => throw StateError('Expected a session-marker update failure'));
      return Left(failure);
    }

    if (!wasRememberMe) {
      final Either<Failure, Unit> tokenRemovalResult = await localDataSourceAbstraction.removeSavedRefreshToken();
      if (tokenRemovalResult.isLeft()) {
        final Failure failure = tokenRemovalResult.swap().getOrElse(() => throw StateError('Expected a saved-token removal failure'));
        return Left(failure);
      }
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    return const Right(unit);
  }

  @override
  Future<RemoveSavedAccountResultEntity> removeSavedAccount() async {
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(() => throw StateError('Expected a session-marker cleanup failure'));
      return RemoveSavedAccountResultEntity(savedAccountRemoved: false, sessionCleanupFailure: failure);
    }

    final Either<Failure, Unit> tokenRemovalResult = await localDataSourceAbstraction.removeSavedRefreshToken();
    if (tokenRemovalResult.isLeft()) {
      final Failure failure = tokenRemovalResult.swap().getOrElse(() => throw StateError('Expected a saved-token removal failure'));
      return RemoveSavedAccountResultEntity(savedAccountRemoved: false, savedAccountRemovalFailure: failure);
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    Failure? sessionCleanupFailure;
    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.setWasRememberMe(wasRememberMe: false);
    if (rememberMeResult.isLeft()) {
      sessionCleanupFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me cleanup failure'));
    }

    return RemoveSavedAccountResultEntity(savedAccountRemoved: true, sessionCleanupFailure: sessionCleanupFailure);
  }

  @override
  Future<InvalidSessionCleanupResultEntity> clearInvalidSession() async {
    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    Failure? cleanupFailure;
    final Either<Failure, Unit> tokenRemovalResult = await localDataSourceAbstraction.removeSavedRefreshToken();
    if (tokenRemovalResult.isLeft()) {
      cleanupFailure = tokenRemovalResult.swap().getOrElse(() => throw StateError('Expected an invalid-token cleanup failure'));
    }

    return clearSessionMarkers(cleanupFailure: cleanupFailure);
  }

  Future<InvalidSessionCleanupResultEntity> clearSessionMarkers({required Failure? cleanupFailure}) async {
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: false);

    if (sessionResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = sessionResult.swap().getOrElse(() => throw StateError('Expected a session-marker cleanup failure'));
    }

    return clearRememberMeMarker(cleanupFailure: cleanupFailure, shouldGoToLogin: sessionResult.isRight());
  }

  Future<InvalidSessionCleanupResultEntity> clearRememberMeMarker({required Failure? cleanupFailure, required bool shouldGoToLogin}) async {
    final Either<Failure, Unit> rememberMeResult = await localDataSourceAbstraction.setWasRememberMe(wasRememberMe: false);
    if (rememberMeResult.isLeft() && cleanupFailure == null) {
      cleanupFailure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me cleanup failure'));
    }

    return InvalidSessionCleanupResultEntity(shouldGoToLogin: shouldGoToLogin, cleanupFailure: cleanupFailure);
  }

  @override
  Future<Either<Failure, SessionLogoutResultEntity>> logout() async {
    final Either<Failure, bool> rememberMeResult = localDataSourceAbstraction.getWasRememberMe();
    if (rememberMeResult.isLeft()) {
      final Failure failure = rememberMeResult.swap().getOrElse(() => throw StateError('Expected a Remember Me preference failure'));
      return Left(failure);
    }

    final bool wasRememberMe = rememberMeResult.getOrElse(() => false);
    final Either<Failure, Unit> sessionResult = await localDataSourceAbstraction.setSessionLoggedIn(isLoggedIn: false);
    if (sessionResult.isLeft()) {
      final Failure failure = sessionResult.swap().getOrElse(() => throw StateError('Expected a logout session-marker failure'));
      return Left(failure);
    }

    Failure? refreshTokenRemovalFailure;
    if (!wasRememberMe) {
      final Either<Failure, Unit> refreshTokenResult = await localDataSourceAbstraction.removeSavedRefreshToken();
      if (refreshTokenResult.isLeft()) {
        refreshTokenRemovalFailure = refreshTokenResult.swap().getOrElse(() => throw StateError('Expected a logout refresh-token failure'));
      }
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;
    return Right(SessionLogoutResultEntity(wasRememberMe: wasRememberMe, refreshTokenRemovalFailure: refreshTokenRemovalFailure));
  }

  @override
  Future<Either<Failure, String>> refreshAccessTokenForNetworkRetry({required CancelToken cancelToken}) async {
    final Either<Failure, SessionRefreshResultEntity> result = await refreshCurrentSession(cancelToken: cancelToken);
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a network session-refresh failure'));
      return Left(failure);
    }

    final SessionRefreshResultEntity refreshedSession = result.getOrElse(() => throw StateError('Expected refreshed session data'));
    return Right(refreshedSession.accessToken);
  }
}
