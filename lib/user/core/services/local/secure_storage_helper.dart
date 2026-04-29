import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:shopping/user/core/failures/cache_failures/cache_failures.dart';

import '../../error/app_error.dart';
import '../../failures/failure_mapper.dart';

class SecureStorageHelper {
  final String refreshTokenEndPoint = 'refresh_token';

  final FlutterSecureStorage flutterSecureStorage;

  SecureStorageHelper({required this.flutterSecureStorage});

  Future<Either<AppError, String>> getData({required String key}) async {
    try {
      final String? result = await flutterSecureStorage.read(key: key);
      if (result != null) {
        return Right(result);
      } else {
        return Left(KeyNotFoundFailure());
      }
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<AppError, Unit>> saveData({
    required String key,
    required dynamic value,
  }) async {
    try {
      await flutterSecureStorage.write(key: key, value: value.toString());
      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<AppError, Unit>> removeData({required String key}) async {
    try {
      await flutterSecureStorage.delete(key: key);
      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<AppError, bool>> containsKey({required String key}) async {
    try {
      final bool result = await flutterSecureStorage.containsKey(key: key);
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
