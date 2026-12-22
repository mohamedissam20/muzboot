import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/shared_secure_storage_methods.dart';
import 'package:shopping/user/modules/splash/data/data_source/local/splash_local_data_source_abstraction.dart';

class SplashLocalDataSourceImplementation
    implements SplashLocalDataSourceAbstraction {
  final CacheHelper cacheHelper;
  final SecureStorageHelper secureStorageHelper;

  const SplashLocalDataSourceImplementation({
    required this.cacheHelper,
    required this.secureStorageHelper,
  });

  @override
  Either<Failure, bool> getOnboardingComplete() {
    return cacheHelper.getBooleanPreference(key: cacheHelper.onBoardingSkipKey);
  }

  @override
  Either<Failure, bool> getLoggedInPreference() {
    return cacheHelper.getBooleanPreference(key: cacheHelper.isLoggedIn);
  }

  @override
  Either<Failure, bool> getRememberMePreference() {
    return cacheHelper.getRememberMePreference();
  }

  @override
  Future<Either<Failure, Unit>> clearActiveSession() {
    return secureStorageHelper.clearActiveSession(cacheHelper: cacheHelper);
  }
}
