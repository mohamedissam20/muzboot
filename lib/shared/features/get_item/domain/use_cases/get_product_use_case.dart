import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/features/get_item/domain/repository_abstraction/get_item_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/address_headers/product/product_address_headers_entity.dart';
import '../../../../../shared/shared_entities_and_models/item/product/product_entity.dart';


class GetProductUseCase{
  final GetItemRepositoryAbstraction repositoryAbstraction;
  const GetProductUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,ProductEntity>> call({required String? accessToken,required ProductAddressHeadersEntity productAddressHeadersEntity,required CancelToken cancelToken})=> repositoryAbstraction.getProduct(accessToken: accessToken,productAddressHeadersEntity: productAddressHeadersEntity,cancelToken: cancelToken);
}