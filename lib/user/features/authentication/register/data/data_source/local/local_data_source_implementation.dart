import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/register/data/data_source/local/local_data_source_abstraction.dart';
import 'package:shopping/user/features/authentication/register/domain/entities/remember_me_persistence_entity.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final SecureStorageHelper secureStorageHelper;
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({
    required this.secureStorageHelper,
    required this.cacheHelper,
  });

  @override
  Future<RememberMePersistenceEntity> persistPreference({
    required bool rememberMe,
    required String refreshToken,
  }) async {
    final List<Failure> failures = [];
    bool refreshTokenStored = false;
    bool refreshTokenRemoved = false;

    if (rememberMe) {
      final tokenResult = await secureStorageHelper.saveData(
        key: secureStorageHelper.refreshTokenEndPoint,
        value: refreshToken,
      );
      if (tokenResult.isLeft()) {
        failures.add(
          tokenResult.swap().getOrElse(
            () => throw StateError('Expected a refresh token save failure'),
          ),
        );
      } else {
        refreshTokenStored = true;
      }

      if (!refreshTokenStored) {
        final cleanupResult = await secureStorageHelper.removeData(
          key: secureStorageHelper.refreshTokenEndPoint,
        );
        if (cleanupResult.isLeft()) {
          failures.add(
            cleanupResult.swap().getOrElse(
              () =>
                  throw StateError('Expected a refresh token cleanup failure'),
            ),
          );
        } else {
          refreshTokenRemoved = true;
        }
      }
    } else {
      final tokenResult = await secureStorageHelper.removeData(
        key: secureStorageHelper.refreshTokenEndPoint,
      );
      if (tokenResult.isLeft()) {
        failures.add(
          tokenResult.swap().getOrElse(
            () => throw StateError('Expected a refresh token removal failure'),
          ),
        );
      } else {
        refreshTokenRemoved = true;
      }
    }

    final bool shouldMarkSessionLoggedIn = rememberMe && refreshTokenStored;
    final sessionResult = await cacheHelper.saveData(
      key: cacheHelper.isLoggedIn,
      value: shouldMarkSessionLoggedIn,
    );
    bool sessionFlagStored = false;
    bool sessionFlagCleared = false;
    if (sessionResult.isLeft()) {
      failures.add(
        sessionResult.swap().getOrElse(
          () => throw StateError('Expected a session marker save failure'),
        ),
      );

      if (shouldMarkSessionLoggedIn) {
        final tokenCleanupResult = await secureStorageHelper.removeData(
          key: secureStorageHelper.refreshTokenEndPoint,
        );
        if (tokenCleanupResult.isLeft()) {
          failures.add(
            tokenCleanupResult.swap().getOrElse(
              () => throw StateError('Expected a saved token cleanup failure'),
            ),
          );
        } else {
          refreshTokenStored = false;
          refreshTokenRemoved = true;
        }
      }

      final sessionCleanupResult = await cacheHelper.removeData(
        key: cacheHelper.isLoggedIn,
      );
      if (sessionCleanupResult.isLeft()) {
        failures.add(
          sessionCleanupResult.swap().getOrElse(
            () => throw StateError('Expected a session marker cleanup failure'),
          ),
        );
      } else {
        sessionFlagCleared = true;
      }
    } else {
      sessionFlagStored = shouldMarkSessionLoggedIn;
      sessionFlagCleared = !shouldMarkSessionLoggedIn;
    }

    return RememberMePersistenceEntity(
      refreshTokenStored: refreshTokenStored,
      refreshTokenRemoved: refreshTokenRemoved,
      sessionFlagStored: sessionFlagStored,
      sessionFlagCleared: sessionFlagCleared,
      failures: failures,
    );
  }
}
