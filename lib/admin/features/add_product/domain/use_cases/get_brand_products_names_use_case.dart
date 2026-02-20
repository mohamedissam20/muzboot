import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../repository_abstraction/add_product_repository_abstraction.dart';

class GetBrandProductsNamesUseCase{
  final AddProductRepositoryAbstraction repositoryAbstraction;
  const GetBrandProductsNamesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<String>>> call({required String partitionId,required String brandId,required CancelToken cancelToken})=> repositoryAbstraction.getBrandProductsNames(partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
}