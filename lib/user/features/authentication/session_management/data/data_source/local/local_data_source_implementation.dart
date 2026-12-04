import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  LocalDataSourceImplementation({
    required this.cacheHelper,
    required this.secureStorageHelper,
  });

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
  Future<Either<Failure, Unit>> saveRememberMePreference({
    required bool value,
  }) {
    return cacheHelper.saveData(key: cacheHelper.wasRememberMe, value: value);
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return secureStorageHelper.getData(
      key: secureStorageHelper.rememberedRefreshTokenEndPoint,
    );
  }

  @override
  Future<Either<Failure, Unit>> saveRememberedRefreshToken({
    required String refreshToken,
  }) {
    return secureStorageHelper.saveData(
      key: secureStorageHelper.rememberedRefreshTokenEndPoint,
      value: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> removeRememberedRefreshToken() {
    return secureStorageHelper.removeData(
      key: secureStorageHelper.rememberedRefreshTokenEndPoint,
    );
  }

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() {
    return secureStorageHelper.getData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
  }

  @override
  Future<Either<Failure, Unit>> saveActiveRefreshToken({
    required String refreshToken,
  }) {
    return secureStorageHelper.saveData(
      key: secureStorageHelper.refreshTokenEndPoint,
      value: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> removeActiveRefreshToken() {
    return secureStorageHelper.removeData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
  }
}
