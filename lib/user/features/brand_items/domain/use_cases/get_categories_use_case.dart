import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/brand_items/domain/repository_abstraction/brand_items_repository_abstraction.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';

class GetCategoriesUseCase{
  final BrandItemsRepositoryAbstraction repositoryAbstraction;
  const GetCategoriesUseCase({required this.repositoryAbstraction,});

  Future<Either<Failure,List<String>>> call({required String? accessToken, required String partitionId, required String brandId, required CancelToken cancelToken,})=> repositoryAbstraction.getCategories(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken,);
}