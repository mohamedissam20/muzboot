import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/gender_type.dart';
import '../entities/location_entity.dart';
import '../entities/user_profile_entity.dart';

abstract class UserProfileRepositoryAbstraction {
  Future<Either<Failure, Unit>> saveBasicInfo({
    required String firstname,
    required String lastname,
    required int age,
    required GenderType gender,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> skipBasicInfo({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, LocationEntity>> saveLocation({
    required double latitude,
    required double longitude,
    required String name,
    required String written,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, Unit>> skipLocation({
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserProfileEntity?>> getUserProfile({
    required CancelToken cancelToken,
  });
}
