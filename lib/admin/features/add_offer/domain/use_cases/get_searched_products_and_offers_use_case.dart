import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_offer/domain/repository_implementation/add_offer_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/item/offer_or_product_abstract_class.dart';

class GetSearchedProductsAndOffersUseCase{
  final AddOfferRepositoryAbstraction repositoryAbstraction;
  const GetSearchedProductsAndOffersUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,List<OfferOrProductAbstractClass>>> call({required String? accessToken,required String searchText, required CancelToken cancelToken,})=> repositoryAbstraction.getSearchedProductsAndOffers(accessToken: accessToken,searchText: searchText, cancelToken: cancelToken,);
}