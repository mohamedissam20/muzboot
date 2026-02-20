import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../../../../../shared/shared_entities_and_models/banner/banner_entity.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetBannersUseCase{
  final HomeRepositoryAbstraction repositoryAbstraction;
  const GetBannersUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<BannerEntity>>> call({required String? accessToken,required CancelToken cancelToken})=> repositoryAbstraction.getBanners(accessToken: accessToken, cancelToken: cancelToken);
}