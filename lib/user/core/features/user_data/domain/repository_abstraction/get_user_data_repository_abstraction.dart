import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_data_entity.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

abstract class GetUserDataRepositoryAbstraction {
  Future<Either<Failure, UserDataEntity>> getUserData({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserEntity>> getUserProfile({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
