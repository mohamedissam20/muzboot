import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/get_product/domain/repository_abstraction/get_product_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import 'package:shopping/shared/shared_entities_and_models/item/product/product_with_real_values.dart';

class GetProductUseCase {
  final GetProductRepoAbstraction repositoryAbstraction;
  const GetProductUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, ProductWithRealValues>> call({
    required String? accessToken,
    required ProductAddressHeadersEntity productAddressHeadersEntity,
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getProduct(
      accessToken: accessToken,
      productAddressHeadersEntity: productAddressHeadersEntity,
      cancelToken: cancelToken,
    );
  }
}
