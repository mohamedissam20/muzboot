import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../../../../shared_entities_and_models/item/real_values_abstract_class.dart';
import '../repository_abstraction/brand_items_repository_abstraction.dart';

class GetSearchedProductsAndOffersUseCase{
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetSearchedProductsAndOffersUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,List<RealValuesAbstractClass>>> call({required String? accessToken,required String searchText, required CancelToken cancelToken,})=> repositoryAbstraction.getSearchedProductsAndOffers(accessToken: accessToken,searchText: searchText, cancelToken: cancelToken,);
}