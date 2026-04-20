import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

import '../entities/banners_with_real_offer_values.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetBannersUseCase {
  final HomeRepositoryAbstraction repositoryAbstraction;

  const GetBannersUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, List<BannersWithRealOfferValues>>> call({
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getBanners(cancelToken: cancelToken);
  }
}
