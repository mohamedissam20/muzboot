import 'dart:io';
import 'package:dartz/dartz.dart';
import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/failures/format_and_file_system_failures.dart';
import 'package:shopping/user/core/failures/key_not_found.dart';
import 'package:shopping/user/core/failures/platform_failure.dart';
import 'package:shopping/user/core/failures/unknown_failure.dart';

class SecureStorageHelper {
  final String refreshTokenEndPoint = 'refresh_token';

  final FlutterSecureStorage flutterSecureStorage;

  SecureStorageHelper({required this.flutterSecureStorage});

  Future<Either<Failure, String>> getData({required String key}) async {
    try {
      final String? result = await flutterSecureStorage.read(key: key);
      if (result != null) {
        return Right(result);
      } else {
        throw KeyNotFoundException();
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
    try {
      await flutterSecureStorage.write(key: key, value: value.toString());
      return const Right(unit);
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

  Future<Either<Failure, Unit>> removeData({required String key}) async {
    try {
      await flutterSecureStorage.delete(key: key);
      return const Right(unit);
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

  Future<Either<Failure, bool>> containsKey({required String key}) async {
    try {
      final bool result = await flutterSecureStorage.containsKey(key: key);
      return Right(result);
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
