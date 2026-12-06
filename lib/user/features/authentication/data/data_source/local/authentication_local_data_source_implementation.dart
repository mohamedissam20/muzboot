import 'package:dartz/dartz.dart';

import '../../../../../core/failures/cache_failures/cache_failures.dart';
import '../../../../../core/failures/failure.dart';
import '../../../../../core/services/local/cache_helper.dart';
import '../../../../../core/services/local/secure_storage_helper.dart';
import '../../../../../core/utils/app_constants.dart';
import 'authentication_local_data_source_abstraction.dart';

class AuthenticationLocalDataSourceImplementation implements PreferencesController, RememberedRefreshTokenController, ActiveRefreshTokenController, LogoutController {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;
  late final PreferencesHandler _preferencesHandler;
  late final RememberedRefreshTokenHandler _rememberedRefreshTokenHandler;
  late final ActiveRefreshTokenHandler _activeRefreshTokenHandler;
  late final LogoutHandler _logoutHandler;

  AuthenticationLocalDataSourceImplementation({required this.cacheHelper, required this.secureStorageHelper}) {
    _preferencesHandler = PreferencesHandler(cacheHelper: cacheHelper, secureStorageHelper: secureStorageHelper);
    _rememberedRefreshTokenHandler = RememberedRefreshTokenHandler(cacheHelper: cacheHelper, secureStorageHelper: secureStorageHelper);
    _activeRefreshTokenHandler = ActiveRefreshTokenHandler(cacheHelper: cacheHelper, secureStorageHelper: secureStorageHelper);
    _logoutHandler = LogoutHandler(cacheHelper: cacheHelper, secureStorageHelper: secureStorageHelper);
  }

  @override
  Either<Failure, dynamic> getLoggedInPreference() => _preferencesHandler.getLoggedInPreference();

  @override
  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) => _preferencesHandler.saveLoggedInPreference(value: value);

  @override
  Either<Failure, dynamic> getRememberMePreference() => _preferencesHandler.getRememberMePreference();

  @override
  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value}) => _preferencesHandler.saveRememberMePreference(value: value);

  @override
  Future<Either<Failure, Unit>> removeRememberMePreference() => _preferencesHandler.removeRememberMePreference();

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() => _rememberedRefreshTokenHandler.getRememberedRefreshToken();

  @override
  Future<Either<Failure, Unit>> saveActiveRefreshToken({required String refreshToken}) => _activeRefreshTokenHandler.saveActiveRefreshToken(refreshToken: refreshToken);

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() => _rememberedRefreshTokenHandler.removeRememberedRefreshToken();

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() => _activeRefreshTokenHandler.getActiveRefreshToken();

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({required String refreshToken}) => _rememberedRefreshTokenHandler.saveRememberedRefreshToken(refreshToken: refreshToken);

  @override
  Future<Either<Failure, Unit>> removeActiveRefreshToken() => _activeRefreshTokenHandler.removeActiveRefreshToken();

  @override
  Future<Either<Failure, Unit>> logout() => _logoutHandler.logout();

  @override
  bool wasRememberMe() => _logoutHandler.wasRememberMe();
}

class PreferencesHandler implements PreferencesController {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const PreferencesHandler({required this.cacheHelper, required this.secureStorageHelper});

  @override
  Either<Failure, dynamic> getLoggedInPreference() {
    return cacheHelper.getData(key: cacheHelper.isLoggedIn);
  }

  @override
  Either<Failure, dynamic> getRememberMePreference() {
    return cacheHelper.getData(key: cacheHelper.wasRememberMe);
  }

  @override
  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: value);
  }

  @override
  Future<Either<Failure, Unit>> saveRememberMePreference({required bool value}) {
    return cacheHelper.saveData(key: cacheHelper.wasRememberMe, value: value);
  }

  @override
  Future<Either<Failure, Unit>> removeRememberMePreference() {
    return cacheHelper.removeData(key: cacheHelper.wasRememberMe);
  }
}

class RememberedRefreshTokenHandler implements RememberedRefreshTokenController {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const RememberedRefreshTokenHandler({required this.cacheHelper, required this.secureStorageHelper});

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
}

class ActiveRefreshTokenHandler implements ActiveRefreshTokenController {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const ActiveRefreshTokenHandler({required this.cacheHelper, required this.secureStorageHelper});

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
}

class LogoutHandler implements LogoutController {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const LogoutHandler({required this.cacheHelper, required this.secureStorageHelper});

  @override
  Future<Either<Failure, Unit>> logout() async {
    final Either<Failure, Unit> removeActiveSessionFromCache = await secureStorageHelper.removeData(key: secureStorageHelper.refreshTokenEndPoint);

    if (removeActiveSessionFromCache.isLeft()) {
      final Failure failure = removeActiveSessionFromCache.swap().getOrElse(() => throw StateError('Expected an active session removal failure'));
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    }

    final Either<Failure, Unit> setSessionMarkerToLogout = await cacheHelper.removeData(key: cacheHelper.isLoggedIn);

    if (setSessionMarkerToLogout.isLeft()) {
      final Failure failure = setSessionMarkerToLogout.swap().getOrElse(() => throw StateError(' Expected a logout session-marker removal failure'));
      if (failure is! CacheKeyNotFoundFailure) return Left(failure);
    }

    AppConstants.accessToken = null;
    AppConstants.refreshToken = null;

    return Right(unit);
  }

  @override
  bool wasRememberMe()=> cacheHelper.wasRememberMeEnabled;
}
