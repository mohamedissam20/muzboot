import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/product_entities/product_entity.dart';

abstract class GetSearchedProductsRepoAbstraction {
  Future<Either<Failure, List<ProductEntity>>> getSearchedProducts({
    required String searchText,
    required CancelToken cancelToken,
  });
}
