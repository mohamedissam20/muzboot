import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/data/data_source/local/authentication_local_data_source_abstraction.dart';

class AuthenticationLocalDataSourceImplementation implements AuthenticationLocalDataSourceAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const AuthenticationLocalDataSourceImplementation({required this.cacheHelper, required this.secureStorageHelper});

  @override
  Either<Failure, bool> getLoggedInPreference() {
    return cacheHelper.getBooleanPreference(key: cacheHelper.isLoggedIn);
  }

  @override
  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: value);
  }

  @override
  Either<Failure, bool> getRememberMePreference() {
    return cacheHelper.getBooleanPreference(key: cacheHelper.wasRememberMe);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value}) {
    return cacheHelper.saveData(key: cacheHelper.wasRememberMe, value: value);
  }

  @override
  Future<Either<Failure, Unit>> removeRememberMePreference() {
    return cacheHelper.removeData(key: cacheHelper.wasRememberMe);
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return secureStorageHelper.getData(key: secureStorageHelper.rememberedRefreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({required String refreshToken}) {
    return secureStorageHelper.saveData(key: secureStorageHelper.rememberedRefreshTokenEndPoint, value: refreshToken);
  }

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return secureStorageHelper.removeData(key: secureStorageHelper.rememberedRefreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() {
    return secureStorageHelper.getData(key: secureStorageHelper.refreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> saveActiveRefreshToken({required String refreshToken}) {
    return secureStorageHelper.saveData(key: secureStorageHelper.refreshTokenEndPoint, value: refreshToken);
  }

  @override
  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return secureStorageHelper.removeData(key: secureStorageHelper.refreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> logout() async {
    final Either<Failure, Unit> activeRefreshTokenCleanupResult = await removeActiveRefreshToken();
    final Either<Failure, Unit> loggedInPreferenceResult = await saveLoggedInPreference(value: false);

    if (activeRefreshTokenCleanupResult.isLeft()) {
      return Left(activeRefreshTokenCleanupResult.swap().getOrElse(() => throw StateError('Expected an active-token cleanup failure')));
    }

    if (loggedInPreferenceResult.isLeft()) {
      return Left(loggedInPreferenceResult.swap().getOrElse(() => throw StateError('Expected a logged-in preference failure')));
    }

    return const Right(unit);
  }
}
