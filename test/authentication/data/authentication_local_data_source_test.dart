import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/data/data_source/local/authentication_local_data_source_implementation.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late SharedPreferences preferences;
  late CacheHelper cacheHelper;
  late RecordingSecureStorageHelper secureStorageHelper;
  late AuthenticationLocalDataSourceImplementation dataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    preferences = await SharedPreferences.getInstance();
    cacheHelper = CacheHelper(sharedPreferences: preferences);
    secureStorageHelper = RecordingSecureStorageHelper();
    dataSource = AuthenticationLocalDataSourceImplementation(
      cacheHelper: cacheHelper,
      secureStorageHelper: secureStorageHelper,
    );
  });

  group('Authentication local preferences', () {
    test('reads onboarding, login, and saved-account preferences', () {
      preferences.setBool('onBoardingSkip', true);
      preferences.setBool('isLoggedIn', true);
      preferences.setBool('wasRememberMe', true);

      expect(dataSource.getOnboardingComplete(), const Right(true));
      expect(dataSource.getLoggedInPreference(), const Right(true));
      expect(dataSource.getRememberMePreference(), const Right(true));
    });

    test('defaults absent boolean preferences to false', () {
      expect(dataSource.getOnboardingComplete(), const Right(false));
      expect(dataSource.getLoggedInPreference(), const Right(false));
      expect(dataSource.getRememberMePreference(), const Right(false));
    });

    test(
      'rejects a corrupted boolean preference instead of treating it as false',
      () {
        preferences.setString('isLoggedIn', 'true');

        final Either<Failure, bool> result = dataSource.getLoggedInPreference();

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          isA<CacheCorruptedFailure>(),
        );
      },
    );

    test('writes and removes the remembered-account marker', () async {
      final Either<Failure, Unit> saveResult = await dataSource
          .saveRememberMePreference(value: true);
      final Either<Failure, Unit> removeResult = await dataSource
          .removeRememberMePreference();

      expect(saveResult.isRight(), isTrue);
      expect(removeResult.isRight(), isTrue);
      expect(dataSource.getRememberMePreference(), const Right(false));
    });
  });

  group('Authentication secure tokens', () {
    test('uses separate keys for active access, active refresh, and remembered refresh tokens', () async {
      await dataSource.saveAccessTokenPreference(accessToken: 'access-1');
      await dataSource.saveActiveRefreshToken(refreshToken: 'active-refresh-1');
      await dataSource.saveRememberedRefreshToken(
        refreshToken: 'remembered-refresh-1',
      );

      expect(
        await dataSource.getAccessTokenPreference(),
        const Right('access-1'),
      );
      expect(
        await dataSource.getActiveRefreshToken(),
        const Right('active-refresh-1'),
      );
      expect(
        await dataSource.getRememberedRefreshToken(),
        const Right('remembered-refresh-1'),
      );
      expect(secureStorageHelper.values, <String, String>{
        'access_token': 'access-1',
        'refresh_token': 'active-refresh-1',
        'remembered_refresh_token': 'remembered-refresh-1',
      });
    });

    test('logout clears only active tokens and logged-in state', () async {
      secureStorageHelper.values.addAll(<String, String>{
        'access_token': 'access-1',
        'refresh_token': 'active-refresh-1',
        'remembered_refresh_token': 'remembered-refresh-1',
      });
      await dataSource.saveRememberMePreference(value: true);

      final Either<Failure, Unit> result = await dataSource.logout();

      expect(result.isRight(), isTrue);
      expect(secureStorageHelper.values, <String, String>{
        'remembered_refresh_token': 'remembered-refresh-1',
      });
      expect(dataSource.getLoggedInPreference(), const Right(false));
      expect(dataSource.getRememberMePreference(), const Right(true));
      expect(secureStorageHelper.calls, <String>[
        'remove:refresh_token',
        'remove:access_token',
      ]);
    });

    test(
      'continues logout cleanup after an earlier token deletion failure',
      () async {
        final CacheWriteFailure failure = CacheWriteFailure(
          message: 'refresh token could not be removed',
          rawError: StateError('secure storage failure'),
          stackTrace: StackTrace.current,
        );
        secureStorageHelper.failures['remove:refresh_token'] = failure;

        final Either<Failure, Unit> result = await dataSource.logout();

        expect(result.isLeft(), isTrue);
        expect(
          result.swap().getOrElse(() => throw StateError('Expected failure')),
          same(failure),
        );
        expect(secureStorageHelper.calls, <String>[
          'remove:refresh_token',
          'remove:access_token',
        ]);
        expect(preferences.getBool('isLoggedIn'), isFalse);
      },
    );

    test('preserves the original secure-storage read failure', () async {
      final CacheReadFailure failure = CacheReadFailure(
        message: 'secure storage is unavailable',
        rawError: StateError('read failure'),
        stackTrace: StackTrace.current,
      );
      secureStorageHelper.failures['get:access_token'] = failure;

      final Either<Failure, String> result = await dataSource
          .getAccessTokenPreference();

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(failure),
      );
    });
  });
}

class RecordingSecureStorageHelper extends SecureStorageHelper {
  RecordingSecureStorageHelper()
    : super(flutterSecureStorage: FlutterSecureStorage());

  final Map<String, String> values = <String, String>{};
  final List<String> calls = <String>[];
  final Map<String, Failure> failures = <String, Failure>{};

  @override
  Future<Either<Failure, String>> getData({required String key}) async {
    calls.add('get:$key');
    final Failure? failure = failures['get:$key'];
    if (failure != null) {
      return Left(failure);
    }
    final String? value = values[key];
    if (value == null) {
      return Left(
        CacheKeyNotFoundFailure(
          key: key,
          rawError: StateError('No test token is stored under $key'),
          stackTrace: StackTrace.current,
        ),
      );
    }
    return Right(value);
  }

  @override
  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    calls.add('save:$key');
    final Failure? failure = failures['save:$key'];
    if (failure != null) {
      return Left(failure);
    }
    values[key] = value.toString();
    return const Right(unit);
  }

  @override
  Future<Either<Failure, Unit>> removeData({required String key}) async {
    calls.add('remove:$key');
    final Failure? failure = failures['remove:$key'];
    if (failure != null) {
      return Left(failure);
    }
    values.remove(key);
    return const Right(unit);
  }
}
