import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/session_management/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final SecureStorageHelper secureStorageHelper;
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({required this.secureStorageHelper, required this.cacheHelper});

  @override
  Future<Either<Failure, String>> getSavedRefreshToken() {
    return secureStorageHelper.getData(key: secureStorageHelper.refreshTokenEndPoint);
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({required String refreshToken}) {
    return secureStorageHelper.saveData(key: secureStorageHelper.refreshTokenEndPoint, value: refreshToken);
  }

  @override
  Future<Either<Failure, Unit>> removeSavedRefreshToken() {
    return secureStorageHelper.removeData(key: secureStorageHelper.refreshTokenEndPoint);
  }

  @override
  Either<Failure, bool> getWasRememberMe() {
    return readBooleanPreference(key: cacheHelper.wasRememberMe);
  }

  @override
  Either<Failure, bool> getSessionLoggedIn() {
    return readBooleanPreference(key: cacheHelper.isLoggedIn);
  }

  @override
  Future<Either<Failure, Unit>> setWasRememberMe({required bool wasRememberMe}) {
    return cacheHelper.saveData(key: cacheHelper.wasRememberMe, value: wasRememberMe);
  }

  @override
  Future<Either<Failure, Unit>> setSessionLoggedIn({required bool isLoggedIn}) {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: isLoggedIn);
  }

  Either<Failure, bool> readBooleanPreference({required String key}) {
    final Either<Failure, dynamic> result = cacheHelper.getData(key: key);

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(() => throw StateError('Expected a cached session value failure'));
      if (failure is CacheKeyNotFoundFailure) return const Right(false);
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => false);
    if (value is! bool) {
      final FormatException error = FormatException('Cached value for $key is not a boolean');
      return Left(CacheCorruptedFailure(message: 'A saved session preference has an invalid value', rawError: error, stackTrace: StackTrace.current));
    }

    return Right(value);
  }
}
