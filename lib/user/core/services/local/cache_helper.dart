import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_exceptions.dart';

import '../../failures/failure.dart';
import '../../failures/failure_mapper.dart';
import '../../failures/platform_failures/platform_failures.dart';

class CacheHelper {
  final SharedPreferences sharedPreferences;

  const CacheHelper({required this.sharedPreferences});

  final String onBoardingSkipKey = 'onBoardingSkip';
  final String isDarkKey = 'dark';
  final String isLoggedIn = 'isLoggedIn';
  final String wasRememberMe = 'wasRememberMe';

  bool get hasLoggedInSession {
    final Either<Failure, dynamic> result = getData(key: isLoggedIn);
    if (result.isLeft()) return false;
    final dynamic isLoggedInValue = result.getOrElse(() => false);
    return isLoggedInValue == true;
  }

  bool get wasRememberMeEnabled {
    final Either<Failure, dynamic> result = getData(key: wasRememberMe);
    if (result.isLeft()) return false;
    final dynamic wasRememberMeValue = result.getOrElse(() => false);
    return wasRememberMeValue == true;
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
    if (value is String) {
      try {
        final bool result = await sharedPreferences.setString(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure());
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    if (value is int) {
      try {
        final bool result = await sharedPreferences.setInt(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure());
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    if (value is bool) {
      try {
        final bool result = await sharedPreferences.setBool(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure());
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    if (value is double) {
      try {
        final bool result = await sharedPreferences.setDouble(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure());
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    if (value is List<String>) {
      try {
        final bool result = await sharedPreferences.setStringList(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure());
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    return Right(unit);
  }

  Future<Either<Failure, Unit>> removeData({required String key}) async {
    try {
      final bool result = await sharedPreferences.remove(key);
      if (result) {
        return Right(unit);
      }
      return Left(UnknownFailure());
    } on PlatformException catch (e, st) {
      return Left(
        PlatformFailure(
          message: e.message ?? 'Platform error',
          rawError: e,
          stackTrace: st,
        ),
      );
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
