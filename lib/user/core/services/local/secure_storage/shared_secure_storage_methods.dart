import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';

extension SharedSecureStorageMethods on SecureStorageHelper {
  Future<Either<Failure, Unit>> saveAccessTokenPreference({
    required String accessToken,
  }) {
    return saveData(key: accessTokenEndPoint, value: accessToken);
  }

  Future<Either<Failure, Unit>> removeAccessTokenPreference() {
    return removeData(key: accessTokenEndPoint);
  }

  Future<Either<Failure, String>> getActiveRefreshToken() {
    return getData(key: refreshTokenEndPoint);
  }

  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) {
    return saveData(key: refreshTokenEndPoint, value: refreshToken);
  }

  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return removeData(key: refreshTokenEndPoint);
  }

  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return getData(key: rememberedRefreshTokenEndPoint);
  }

  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return saveData(key: rememberedRefreshTokenEndPoint, value: refreshToken);
  }

  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return removeData(key: rememberedRefreshTokenEndPoint);
  }

  Future<Either<Failure, Unit>> clearActiveSession({
    required CacheHelper cacheHelper,
  }) async {
    final Either<Failure, Unit> activeRefreshTokenRemovalResult =
        await removeActiveRefreshToken();
    final Either<Failure, Unit> accessTokenRemovalResult =
        await removeAccessTokenPreference();
    final Either<Failure, Unit> loggedInPreferenceResult = await cacheHelper
        .saveLoggedInPreference(value: false);

    if (activeRefreshTokenRemovalResult.isLeft()) {
      return Left(
        activeRefreshTokenRemovalResult.swap().getOrElse(
          () => throw StateError('Expected an active-token cleanup failure'),
        ),
      );
    }

    if (accessTokenRemovalResult.isLeft()) {
      return Left(
        accessTokenRemovalResult.swap().getOrElse(
          () => throw StateError('Expected an access-token cleanup failure'),
        ),
      );
    }

    if (loggedInPreferenceResult.isLeft()) {
      return Left(
        loggedInPreferenceResult.swap().getOrElse(
          () => throw StateError('Expected a logged-in preference failure'),
        ),
      );
    }

    return const Right(unit);
  }
}
