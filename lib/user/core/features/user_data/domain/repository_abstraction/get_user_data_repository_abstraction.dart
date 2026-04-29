import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/user_data/domain/emtities/user_entity.dart';

abstract class GetUserDataRepositoryAbstraction {
  Future<Either<AppError, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
