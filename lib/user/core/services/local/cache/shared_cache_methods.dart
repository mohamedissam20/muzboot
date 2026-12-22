import 'package:dartz/dartz.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/local/cache/cache_helper.dart';

extension SharedCacheMethods on CacheHelper {
  Either<Failure, bool> getRememberMePreference() {
    return getBooleanPreference(key: wasRememberMe);
  }

  Future<Either<Failure, Unit>> saveRememberMePreference({
    required bool value,
  }) {
    return saveData(key: wasRememberMe, value: value);
  }

  Future<Either<Failure, Unit>> saveLoggedInPreference({required bool value}) {
    return saveData(key: isLoggedIn, value: value);
  }

  Future<Either<Failure, Unit>> removeRememberMePreference() {
    return removeData(key: wasRememberMe);
  }

  Either<Failure, bool> getBooleanPreference({required String key}) {
    final Either<Failure, dynamic> result = getData(key: key);
    if (result.isLeft()) {
      final Failure failure = result.swap().getOrElse(
        () => throw StateError('Expected a preference read failure'),
      );
      if (failure is CacheKeyNotFoundFailure) {
        return const Right(false);
      }
      return Left(failure);
    }

    final dynamic value = result.getOrElse(() => false);
    if (value is! bool) {
      final FormatException error = FormatException(
        'Cached value for $key is not a boolean',
      );
      return Left(
        CacheCorruptedFailure(
          message: 'A saved cache preference has an invalid value',
          rawError: error,
          stackTrace: StackTrace.current,
        ),
      );
    }

    return Right(value);
  }
}
