import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/user_data/domain/entities/user_entity.dart';

import '../../../item/domain/entities/product_entities/product_address_headers_entity.dart';

abstract class GetUserDataRepositoryAbstraction {
  Future<Either<Failure, List<ProductAddressHeadersEntity>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
