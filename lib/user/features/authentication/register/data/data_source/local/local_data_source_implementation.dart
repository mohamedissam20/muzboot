import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final SecureStorageHelper secureStorageHelper;
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({
    required this.secureStorageHelper,
    required this.cacheHelper,
  });

  @override
  Future<Either<Failure, Unit>> removeRefreshToken() {
    return secureStorageHelper.removeData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
  }

  @override
  Future<Either<Failure, Unit>> saveRefreshToken({
    required String refreshToken,
  }) {
    return secureStorageHelper.saveData(
      key: secureStorageHelper.refreshTokenEndPoint,
      value: refreshToken,
    );
  }

  @override
  Future<Either<Failure, Unit>> setWasRememberMe({
    required bool wasRememberMe,
  }) {
    return cacheHelper.saveData(
      key: cacheHelper.wasRememberMe,
      value: wasRememberMe,
    );
  }

  @override
  Future<Either<Failure, Unit>> setSessionLoggedIn({required bool isLoggedIn}) {
    return cacheHelper.saveData(key: cacheHelper.isLoggedIn, value: isLoggedIn);
  }
}
