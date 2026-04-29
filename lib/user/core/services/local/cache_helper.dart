import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../error/app_error.dart';
import '../../failures/cache_failures/cache_failures.dart';
import '../../failures/failure_mapper.dart';
import '../../failures/platform_failures/platform_failures.dart';

class CacheHelper {
  final SharedPreferences sharedPreferences;

  const CacheHelper({required this.sharedPreferences});

  final String onBoardingSkipKey = 'onBoardingSkip';
  final String isDarkKey = 'dark';
  final String remindMe = 'remindMe';
  final String isLoggedIn = 'isLoggedIn';

  Either<AppError, dynamic> getData({required String key}) {
    try {
      final result = sharedPreferences.get(key);

      if (result == null) {
        return Left(KeyNotFoundFailure());
      } else {
        return Right(result);
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<AppError, Unit>> saveData({required String key, required dynamic value}) async {
    if (value is String) {
      try {
        final bool result = await sharedPreferences.setString(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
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
        return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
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
        return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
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
        return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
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
        return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
      } catch (e, st) {
        return Left(FailureMapper.fromObject(e, st));
      }
    }
    return Right(unit);
  }

  Future<Either<AppError, Unit>> removeData({required String key}) async {
    try {
      final bool result = await sharedPreferences.remove(key);
      if (result) {
        return Right(unit);
      }
      return Left(AppError(message: "unknown failure", type: "UNKNOWN_FAILURE", errorCategory: ErrorCategory.system));
    } on PlatformException catch (e, st) {
      return Left(
        PlatformFailure(raw: e, stackTrace: st, message: e.message ?? 'Platform error', type: e.code, errorCategory: ErrorCategory.system),
      );
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
