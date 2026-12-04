import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/core/services/local/secure_storage_helper.dart';
import 'package:shopping/user/features/authentication/account_access/data/data_source/local/local_data_source_implementation.dart'
    as auth_local;

void main() {
  late SharedPreferences sharedPreferences;
  late auth_local.LocalDataSourceImplementation dataSource;

  setUp(() async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    sharedPreferences = await SharedPreferences.getInstance();
    dataSource = auth_local.LocalDataSourceImplementation(
      secureStorageHelper: SecureStorageHelper(
        flutterSecureStorage: const FlutterSecureStorage(),
      ),
      cacheHelper: CacheHelper(sharedPreferences: sharedPreferences),
    );
  });

  group('Remembered email local data source', () {
    test('missing email resolves to null instead of an error', () async {
      final Either<Failure, String?> result = await dataSource
          .getRememberedEmail();

      expect(result.isRight(), isTrue);
      expect(result.getOrElse(() => 'unexpected'), isNull);
    });

    test('read normalizes an existing saved email', () async {
      await sharedPreferences.setString(
        auth_local.LocalDataSourceImplementation.rememberedEmailKey,
        '  TEST@EXAMPLE.INVALID ',
      );

      final Either<Failure, String?> result = await dataSource
          .getRememberedEmail();

      expect(result.getOrElse(() => null), 'test@example.invalid');
    });

    test('malformed non-string cache value is rejected', () async {
      await sharedPreferences.setInt(
        auth_local.LocalDataSourceImplementation.rememberedEmailKey,
        42,
      );

      final Either<Failure, String?> result = await dataSource
          .getRememberedEmail();

      expect(result.isLeft(), isTrue);
    });

    test(
      'save normalizes the email and disabling remember removes it',
      () async {
        final Either<Failure, Unit> saveResult = await dataSource
            .setRememberedEmail(email: '  TEST@EXAMPLE.INVALID ');

        expect(saveResult.isRight(), isTrue);
        expect(
          sharedPreferences.getString(
          auth_local.LocalDataSourceImplementation.rememberedEmailKey,
          ),
          'test@example.invalid',
        );

        final Either<Failure, Unit> removeResult = await dataSource
            .setRememberedEmail(email: '   ');

        expect(removeResult.isRight(), isTrue);
        expect(
          sharedPreferences.containsKey(
            auth_local.LocalDataSourceImplementation.rememberedEmailKey,
          ),
          isFalse,
        );
      },
    );
  });
}
