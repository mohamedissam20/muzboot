import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_address_headers_entity.dart';

import '../../../failures/failure.dart';

abstract class LikeAndDislikeRepositoryAbstraction {
  Future<Either<Failure, Unit>> like({
    required String userId,
    required ProductAddressHeadersEntity item,
    required CancelToken cancelToken,
  });
  Future<Either<Failure, Unit>> unlike({
    required String userId,
    required String itemId,
    required CancelToken cancelToken,
  });
}
