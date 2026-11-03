import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';

class RememberMePersistenceResult {
  final bool refreshTokenStored;
  final bool sessionFlagStored;
  final List<Failure> failures;

  const RememberMePersistenceResult({
    required this.refreshTokenStored,
    required this.sessionFlagStored,
    required this.failures,
  });

  bool get automaticLoginEnabled => refreshTokenStored && sessionFlagStored;
}

Future<RememberMePersistenceResult> persistRememberMePreference({
  required bool rememberMe,
  required String refreshToken,
  required SecureStorageHelper secureStorageHelper,
  required CacheHelper cacheHelper,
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
  bool refreshTokenStored = tokenResult.fold((failure) {
    failures.add(failure);
    return false;
  }, (_) => rememberMe);

  if (rememberMe && !refreshTokenStored) {
    // A failed write may leave a token from an older account. Best-effort
    // removal prevents that account from being offered as the new one.
    final cleanupResult = await secureStorageHelper.removeData(
      key: secureStorageHelper.refreshTokenEndPoint,
    );
    cleanupResult.fold(failures.add, (_) {});
  }

  // A failed unchecked removal must never leave the old token marked as an
  // active automatic-login session. RemindMe can still offer it explicitly.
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

  return RememberMePersistenceResult(
    refreshTokenStored: refreshTokenStored,
    sessionFlagStored: sessionFlagStored,
    failures: failures,
  );
}
