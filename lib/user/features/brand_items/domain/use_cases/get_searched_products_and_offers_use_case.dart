import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

class GetSearchedProductsAndOffersUseCase{
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetSearchedProductsAndOffersUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,List<OfferOrProductAbstractClass>>> call({required String? accessToken,required String searchText, required CancelToken cancelToken,})=> repositoryAbstraction.getSearchedProductsAndOffers(accessToken: accessToken,searchText: searchText, cancelToken: cancelToken,);
}