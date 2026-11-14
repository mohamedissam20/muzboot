import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/failures/failure_mapper.dart';
import 'package:shopping/user/core/services/local/cache_helper.dart';
import 'package:shopping/user/features/authentication/splash/data/data_source/local/local_data_source_abstraction.dart';

class LocalDataSourceImplementation implements LocalDataSourceAbstraction {
  final CacheHelper cacheHelper;

  LocalDataSourceImplementation({required this.cacheHelper});

  @override
  Either<Failure, bool> getOnboardingComplete() {
    return readBoolean(key: cacheHelper.onBoardingSkipKey);
  }

  @override
  Either<Failure, bool> getLoggedInSession() {
    return readBoolean(key: cacheHelper.isLoggedIn);
  }

  @override
  Either<Failure, bool> getRememberMePreference() {
    return readBoolean(key: cacheHelper.wasRememberMe);
  }

  Either<Failure, bool> readBoolean({required String key}) {
    final Either<Failure, dynamic> result;
    try {
      result = cacheHelper.getData(key: key);
    } catch (error, stackTrace) {
      return Left(FailureMapper.fromObject(error, stackTrace));
    }

    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a cached-value failure'),
      );
      if (failure is CacheKeyNotFoundFailure) return const Right(false);
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => false);
    if (value is! bool) {
      final FormatException error = FormatException(
        'Cached value for $key is not a boolean',
      );
      return Left(
        CacheCorruptedFailure(
          message: 'A saved startup preference has an invalid value',
          rawError: error,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(value);
  }
}
