import 'package:dartz/dartz.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../failures/failure.dart';
import '../../failures/cache_failures/cache_exceptions.dart';
import '../../failures/failure_mapper.dart';

class SecureStorageHelper {
  final String accessTokenEndPoint = 'access_token';
  final String refreshTokenEndPoint = 'refresh_token';
  final String rememberedRefreshTokenEndPoint = 'remembered_refresh_token';

  final FlutterSecureStorage flutterSecureStorage;

  SecureStorageHelper({required this.flutterSecureStorage});

  Future<Either<Failure, String>> getData({required String key}) async {
    try {
      final String? result = await flutterSecureStorage.read(key: key);
      if (result != null) {
        return Right(result);
      } else {
        throw KeyNotFoundException(key);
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
      await flutterSecureStorage.write(key: key, value: value.toString());
      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, Unit>> removeData({required String key}) async {
    try {
      await flutterSecureStorage.delete(key: key);
      return const Right(unit);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }

  Future<Either<Failure, bool>> containsKey({required String key}) async {
    try {
      final bool result = await flutterSecureStorage.containsKey(key: key);
      return Right(result);
    } catch (e, st) {
      return Left(FailureMapper.fromObject(e, st));
    }
  }
}
