import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/admin/features/submit_offer/domain/repository_abstraction/submit_offer_repository_abstraction.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';

class GetBrandOffersNamesUseCase{
  final SubmitOfferRepositoryAbstraction repositoryAbstraction;
  const GetBrandOffersNamesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<String>>> call({required String? accessToken,required String partitionId,required String brandId,required CancelToken cancelToken,})=>repositoryAbstraction.getBrandOffersNames(accessToken: accessToken, partitionId: partitionId, brandId: brandId, cancelToken: cancelToken);
}