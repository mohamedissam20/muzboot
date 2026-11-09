import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/remember_me_local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';

class RememberMeLocalDataSourceImplementation
    implements RememberMeLocalDataSourceAbstraction {
  final SecureStorageHelper secureStorageHelper;
  final CacheHelper cacheHelper;

  RememberMeLocalDataSourceImplementation({
    required this.secureStorageHelper,
    required this.cacheHelper,
  });

  @override
  Future<RememberMePersistenceEntity> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  }) async {
    final tokenResult = rememberMe
        ? await secureStorageHelper.saveData(
            key: secureStorageHelper.refreshTokenEndPoint,
            value: refreshToken,
          )
        : await secureStorageHelper.removeData(
            key: secureStorageHelper.refreshTokenEndPoint,
          );

    final List<Failure> failures = [];
    final bool refreshTokenStored = tokenResult.fold((failure) {
      failures.add(failure);
      return false;
    }, (_) => rememberMe);

    if (rememberMe && !refreshTokenStored) {
      final cleanupResult = await secureStorageHelper.removeData(
        key: secureStorageHelper.refreshTokenEndPoint,
      );
      cleanupResult.fold(failures.add, (_) {});
    }

    final bool shouldMarkSessionLoggedIn = rememberMe && refreshTokenStored;
    final sessionResult = await cacheHelper.saveData(
      key: cacheHelper.isLoggedIn,
      value: shouldMarkSessionLoggedIn,
    );
    bool sessionFlagStored = sessionResult.fold((failure) {
      failures.add(failure);
      return false;
    }, (_) => true);

    if (!shouldMarkSessionLoggedIn && !sessionFlagStored) {
      final cleanupResult = await cacheHelper.removeData(
        key: cacheHelper.isLoggedIn,
      );
      cleanupResult.fold(failures.add, (_) => sessionFlagStored = true);
    }

    return RememberMePersistenceEntity(
      refreshTokenStored: refreshTokenStored,
      sessionFlagStored: sessionFlagStored,
      failures: failures,
    );
  }
}
