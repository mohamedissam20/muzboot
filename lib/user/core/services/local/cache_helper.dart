import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/format_and_file_system_failures.dart';
import 'package:shopping/user/core/failures/key_not_found.dart';
import 'package:shopping/user/core/failures/platform_failure.dart';
import 'package:shopping/user/core/failures/unknown_failure.dart';

class CacheHelper {
  final SharedPreferences sharedPreferences;
  const CacheHelper({required this.sharedPreferences});

  final String onBoardingSkipKey = 'onBoardingSkip';
  final String isDarkKey = 'dark';
  final String remindMe = 'remindMe';
  final String isLoggedIn = 'isLoggedIn';

  Either<Failure, dynamic> getData({required String key}) {
    try {
      final result = sharedPreferences.get(key);

      if (result == null) {
        throw KeyNotFoundException();
      } else {
        return Right(result);
      }
    } on PlatformException catch (e) {
      return Left(
        PlatformFailure('Platform error: ${e.message}', code: e.code),
      );
    } on MissingPluginException {
      return Left(MissingPluginFailure('Secure storage plugin missing'));
    } on FormatException catch (e) {
      return Left(FormatFailure('Format error: ${e.message}'));
    } on FileSystemException catch (e) {
      return Left(FileSystemFailure('IO error: $e'));
    } on KeyNotFoundException catch (e) {
      return Left(KeyNotFoundFailure(e.message));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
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
        return Left(UnknownFailure('Unexpected error'));
      } on PlatformException catch (e) {
        return Left(
          PlatformFailure('Platform error: ${e.message}', code: e.code),
        );
      } on MissingPluginException {
        return Left(MissingPluginFailure('Secure storage plugin missing'));
      } on FormatException catch (e) {
        return Left(FormatFailure('Format error: ${e.message}'));
      } on FileSystemException catch (e) {
        return Left(FileSystemFailure('IO error: $e'));
      } catch (e) {
        return Left(UnknownFailure('Unexpected error: $e'));
      }
    }
    if (value is int) {
      try {
        final bool result = await sharedPreferences.setInt(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure('Unexpected error'));
      } on PlatformException catch (e) {
        return Left(
          PlatformFailure('Platform error: ${e.message}', code: e.code),
        );
      } on MissingPluginException {
        return Left(MissingPluginFailure('Secure storage plugin missing'));
      } on FormatException catch (e) {
        return Left(FormatFailure('Format error: ${e.message}'));
      } on FileSystemException catch (e) {
        return Left(FileSystemFailure('IO error: $e'));
      } catch (e) {
        return Left(UnknownFailure('Unexpected error: $e'));
      }
    }
    if (value is bool) {
      try {
        final bool result = await sharedPreferences.setBool(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure('Unexpected error'));
      } on PlatformException catch (e) {
        return Left(
          PlatformFailure('Platform error: ${e.message}', code: e.code),
        );
      } on MissingPluginException {
        return Left(MissingPluginFailure('Secure storage plugin missing'));
      } on FormatException catch (e) {
        return Left(FormatFailure('Format error: ${e.message}'));
      } on FileSystemException catch (e) {
        return Left(FileSystemFailure('IO error: $e'));
      } catch (e) {
        return Left(UnknownFailure('Unexpected error: $e'));
      }
    }
    if (value is double) {
      try {
        final bool result = await sharedPreferences.setDouble(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure('Unexpected error'));
      } on PlatformException catch (e) {
        return Left(
          PlatformFailure('Platform error: ${e.message}', code: e.code),
        );
      } on MissingPluginException {
        return Left(MissingPluginFailure('Secure storage plugin missing'));
      } on FormatException catch (e) {
        return Left(FormatFailure('Format error: ${e.message}'));
      } on FileSystemException catch (e) {
        return Left(FileSystemFailure('IO error: $e'));
      } catch (e) {
        return Left(UnknownFailure('Unexpected error: $e'));
      }
    }
    if (value is List<String>) {
      try {
        final bool result = await sharedPreferences.setStringList(key, value);
        if (result) {
          return Right(unit);
        }
        return Left(UnknownFailure('Unexpected error'));
      } on PlatformException catch (e) {
        return Left(
          PlatformFailure('Platform error: ${e.message}', code: e.code),
        );
      } on MissingPluginException {
        return Left(MissingPluginFailure('Secure storage plugin missing'));
      } on FormatException catch (e) {
        return Left(FormatFailure('Format error: ${e.message}'));
      } on FileSystemException catch (e) {
        return Left(FileSystemFailure('IO error: $e'));
      } catch (e) {
        return Left(UnknownFailure('Unexpected error: $e'));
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
      return Left(UnknownFailure('Unexpected error'));
    } on PlatformException catch (e) {
      return Left(
        PlatformFailure('Platform error: ${e.message}', code: e.code),
      );
    } on MissingPluginException {
      return Left(MissingPluginFailure('Secure storage plugin missing'));
    } on FormatException catch (e) {
      return Left(FormatFailure('Format error: ${e.message}'));
    } on FileSystemException catch (e) {
      return Left(FileSystemFailure('IO error: $e'));
    } catch (e) {
      return Left(UnknownFailure('Unexpected error: $e'));
    }
  }
}
