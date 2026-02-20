import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_offer/domain/repository_implementation/add_offer_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/list_adn_load_more_result/product_list_and_load_more_entity.dart';

class GetCategoryProductsUseCase{
  final AddOfferRepositoryAbstraction repositoryAbstraction;
  const GetCategoryProductsUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,ProductListAndLoadMoreEntity>> call({required String? accessToken, required String partitionId, required String brandId, required String categoryId, required CancelToken cancelToken,})=> repositoryAbstraction.getCategoryProducts(accessToken: accessToken, partitionId: partitionId, brandId: brandId, categoryId: categoryId, cancelToken: cancelToken,);
}