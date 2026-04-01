import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

abstract class GetProductRepoAbstraction {
  Future<Either<Failure, ProductWithRealValues>> getProduct({
    required String? accessToken,
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  });
}

