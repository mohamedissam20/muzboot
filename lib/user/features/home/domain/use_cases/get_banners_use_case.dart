import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/banner/banners_with_real_offer_values.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetBannersUseCase{
  final HomeRepositoryAbstraction repositoryAbstraction;
  const GetBannersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<BannersWithRealOfferValues>>> call({required String? accessToken,required CancelToken cancelToken})=> repositoryAbstraction.getBanners(accessToken: accessToken, cancelToken: cancelToken);
}