import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/platform_failures/platform_failures.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage/secure_storage_helper.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('CacheHelper', () {
    test('reads missing keys as typed cache failures', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final CacheHelper cache = CacheHelper(sharedPreferences: preferences);

      final Either<Failure, dynamic> result = cache.getData(key: 'missing');

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<CacheKeyNotFoundFailure>(),
      );
    });

    test('saves and reads every supported SharedPreferences value', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final CacheHelper cache = CacheHelper(sharedPreferences: preferences);
      final List<Object> values = <Object>[
        'text',
        42,
        true,
        2.5,
        <String>['one', 'two'],
      ];

      for (int index = 0; index < values.length; index++) {
        final String key = 'value-$index';
        final Either<Failure, Unit> saveResult = await cache.saveData(
          key: key,
          value: values[index],
        );
        final Either<Failure, dynamic> readResult = cache.getData(key: key);

        expect(saveResult, const Right(unit));
        expect(
          readResult.getOrElse(
            () => throw StateError('Expected a saved preference'),
          ),
          values[index],
        );
      }
    });

    test('rejects unsupported values and removes saved values', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'saved': 'value',
      });
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final CacheHelper cache = CacheHelper(sharedPreferences: preferences);

      final Either<Failure, Unit> unsupportedResult = await cache.saveData(
        key: 'unsupported',
        value: DateTime.utc(2026),
      );
      final Either<Failure, Unit> removeResult = await cache.removeData(
        key: 'saved',
      );
      final Either<Failure, dynamic> readResult = cache.getData(key: 'saved');

      expect(unsupportedResult.isLeft(), isTrue);
      expect(
        unsupportedResult.swap().getOrElse(
          () => throw StateError('Expected unsupported-value failure'),
        ),
        isA<CacheWriteFailure>(),
      );
      expect(removeResult, const Right(unit));
      expect(readResult.isLeft(), isTrue);
    });
  });

  group('SecureStorageHelper', () {
    test('saves, reads, checks, and removes a secure value', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final SecureStorageHelper storage = SecureStorageHelper(
        flutterSecureStorage: const FlutterSecureStorage(),
      );

      final Either<Failure, Unit> saveResult = await storage.saveData(
        key: 'access-token',
        value: 'fake-token',
      );
      final Either<Failure, String> readResult = await storage.getData(
        key: 'access-token',
      );
      final Either<Failure, bool> containsResult = await storage.containsKey(
        key: 'access-token',
      );
      final Either<Failure, Unit> removeResult = await storage.removeData(
        key: 'access-token',
      );
      final Either<Failure, bool> missingResult = await storage.containsKey(
        key: 'access-token',
      );

      expect(saveResult, const Right(unit));
      expect(readResult, const Right('fake-token'));
      expect(containsResult, const Right(true));
      expect(removeResult, const Right(unit));
      expect(missingResult, const Right(false));
    });

    test('maps a missing secure value and platform errors', () async {
      FlutterSecureStorage.setMockInitialValues(<String, String>{});
      final SecureStorageHelper storage = SecureStorageHelper(
        flutterSecureStorage: const FlutterSecureStorage(),
      );
      final Either<Failure, String> missingResult = await storage.getData(
        key: 'missing',
      );
      final SecureStorageHelper failingStorage = SecureStorageHelper(
        flutterSecureStorage: const FailingSecureStorage(),
      );
      final Either<Failure, String> platformResult = await failingStorage
          .getData(key: 'value');

      expect(missingResult.isLeft(), isTrue);
      expect(
        missingResult.swap().getOrElse(
          () => throw StateError('Expected missing-key failure'),
        ),
        isA<CacheKeyNotFoundFailure>(),
      );
      expect(platformResult.isLeft(), isTrue);
      expect(
        platformResult.swap().getOrElse(
          () => throw StateError('Expected platform failure'),
        ),
        isA<NativeChannelFailure>(),
      );
    });
  });
}

class FailingSecureStorage extends FlutterSecureStorage {
  const FailingSecureStorage();

  @override
  Future<String?> read({
    required String key,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    throw PlatformException(code: 'test-storage-failure');
  }
}
