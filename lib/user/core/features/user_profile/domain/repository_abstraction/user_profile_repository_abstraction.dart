import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';

import '../entities/user_profile_entity.dart';

abstract class UserProfileRepositoryAbstraction {
  Future<Either<Failure, UserProfileEntity?>> getUserProfile({
    required CancelToken cancelToken,
  });
}
