import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/add_offer/domain/repository_implementation/add_offer_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';

class GetCategoriesUseCase{
  final AddOfferRepositoryAbstraction repositoryAbstraction;
  const GetCategoriesUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,List<String>>> call({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,})=> repositoryAbstraction.getCategories(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken,);
}