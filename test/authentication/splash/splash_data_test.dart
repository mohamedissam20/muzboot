import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/error_mapper.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_implementation.dart';
import 'package:shopping/user/features/authentication/splash/data/repository_implementation/splash_repository_implementation.dart';

import 'splash_test_fakes.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Splash local data source', () {
    test('treats a missing onboarding preference as incomplete', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final LocalDataSourceImplementation dataSource =
          LocalDataSourceImplementation(
            cacheHelper: CacheHelper(sharedPreferences: preferences),
          );

      final Either<Failure, bool> result = dataSource.getOnboardingComplete();

      expect(result, const Right(false));
    });

    test('reads a saved onboarding boolean', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'onBoardingSkip': true,
      });
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final LocalDataSourceImplementation dataSource =
          LocalDataSourceImplementation(
            cacheHelper: CacheHelper(sharedPreferences: preferences),
          );

      final Either<Failure, bool> result = dataSource.getOnboardingComplete();

      expect(result, const Right(true));
    });

    test('returns cache corruption for a non-boolean saved value', () async {
      SharedPreferences.setMockInitialValues(<String, Object>{
        'onBoardingSkip': 'true',
      });
      final SharedPreferences preferences =
          await SharedPreferences.getInstance();
      final LocalDataSourceImplementation dataSource =
          LocalDataSourceImplementation(
            cacheHelper: CacheHelper(sharedPreferences: preferences),
          );

      final Either<Failure, bool> result = dataSource.getOnboardingComplete();

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<CacheCorruptedFailure>(),
      );
    });

    test('returns the cache helper failure when storage throws', () {
      final LocalDataSourceImplementation dataSource =
          LocalDataSourceImplementation(
            cacheHelper: CacheHelper(
              sharedPreferences: ThrowingSharedPreferences(),
            ),
          );

      final Either<Failure, bool> result = dataSource.getOnboardingComplete();

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        isA<InvalidStateFailure>(),
      );
    });

    test('passes through cache read failures', () async {
      final CacheReadFailure failure = CacheReadFailure(
        rawError: StateError('preferences read failed'),
        stackTrace: StackTrace.current,
      );
      final FakeSplashLocalDataSource localDataSource =
          FakeSplashLocalDataSource(result: Left(failure));
      final SplashRepositoryImplementation repository =
          SplashRepositoryImplementation(
            localDataSourceAbstraction: localDataSource,
          );

      final Either<Failure, bool> result = repository.getOnboardingComplete();

      expect(result.isLeft(), isTrue);
      expect(
        result.swap().getOrElse(() => throw StateError('Expected failure')),
        same(failure),
      );
      expect(localDataSource.calls, 1);
    });
  });
}

class ThrowingSharedPreferences implements SharedPreferences {
  @override
  Object? get(String key) => throw StateError('preferences read failed');

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
