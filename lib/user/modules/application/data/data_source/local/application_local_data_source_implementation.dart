import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/shared_secure_storage_methods.dart';
import 'package:shopping/user/modules/application/data/data_source/local/application_local_data_source_abstraction.dart';

class ApplicationLocalDataSourceImplementation
    implements ApplicationLocalDataSourceAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const ApplicationLocalDataSourceImplementation({
    required this.cacheHelper,
    required this.secureStorageHelper,
  });

  @override
  Either<Failure, bool> getRememberMePreference() {
    return cacheHelper.getRememberMePreference();
  }

  @override
  Future<Either<Failure, String>> getActiveRefreshToken() {
    return secureStorageHelper.getActiveRefreshToken();
  }

  @override
  Future<Either<Failure, String>> getRememberedRefreshToken() {
    return secureStorageHelper.getRememberedRefreshToken();
  }

  @override
  Future<Either<Failure, Unit>> clearActiveSession() {
    return secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
  }
}
