import 'package:dartz/dartz.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_exceptions.dart';

import '../../failures/cache_failures/cache_failures.dart';
import '../../failures/failure.dart';
import '../../failures/failure_mapper.dart';

class CacheHelper {
  final SharedPreferences sharedPreferences;

  const CacheHelper({required this.sharedPreferences});

  final String onBoardingSkipKey = 'onBoardingSkip';
  final String isDarkKey = 'dark';
  final String isLoggedIn = 'isLoggedIn';
  final String wasRememberMe = 'wasRememberMe';

  Either<Failure, bool> getBooleanPreference({required String key}) {
    Either<Failure, dynamic> result = getData(key: key);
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

  Either<Failure, dynamic> getData({required String key}) {
    try {
      final Object? result = sharedPreferences.get(key);

      if (result == null) {
        throw KeyNotFoundException(key);
      } else {
        return Right(result);
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    try {
      final bool saved;
      if (value is String) {
        saved = await sharedPreferences.setString(key, value);
      } else if (value is int) {
        saved = await sharedPreferences.setInt(key, value);
      } else if (value is bool) {
        saved = await sharedPreferences.setBool(key, value);
      } else if (value is double) {
        saved = await sharedPreferences.setDouble(key, value);
      } else if (value is List<String>) {
        saved = await sharedPreferences.setStringList(key, value);
      } else {
        return Left(
          CacheWriteFailure(
            message: 'The cache value type is not supported',
            rawError: ArgumentError(
              'SharedPreferences supports String, int, bool, double, and List<String>',
            ),
            stackTrace: StackTrace.current,
          ),
        );
      }

      if (!saved) {
        return Left(
          CacheWriteFailure(
            rawError: StateError('SharedPreferences did not save the value'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, Unit>> removeData({required String key}) async {
    try {
      final bool result = await sharedPreferences.remove(key);
      if (!result) {
        return Left(
          CacheWriteFailure(
            rawError: StateError('SharedPreferences did not remove the value'),
            stackTrace: StackTrace.current,
          ),
        );
      }

      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
