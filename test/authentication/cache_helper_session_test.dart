import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';
import 'package:shopping/user/core/services/local/cache/shared_cache_methods.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'reads boolean session preferences and rejects malformed cached values',
    () async {
      for (final Object? value in <Object?>[null, false, true, 'true', 1]) {
        SharedPreferences.setMockInitialValues({
          if (value != null) 'isLoggedIn': value,
        });
        final preferences = await SharedPreferences.getInstance();
        final cache = CacheHelper(sharedPreferences: preferences);

        final Either<Failure, bool> result = cache.getBooleanPreference(
          key: cache.isLoggedIn,
        );

        if (value == null) {
          expect(result, const Right(false), reason: 'value: $value');
        } else if (value is bool) {
          expect(result, Right(value), reason: 'value: $value');
        } else {
          expect(result.isLeft(), isTrue, reason: 'value: $value');
          expect(
            result.swap().getOrElse(() => throw StateError('Expected failure')),
            isA<CacheCorruptedFailure>(),
            reason: 'value: $value',
          );
        }
      }
    },
  );
}
