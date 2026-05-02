import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';

import '../repository_abstraction/home_repository_abstraction.dart';

class GetBannersUseCase {
  final HomeRepositoryAbstraction repositoryAbstraction;

  const GetBannersUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, List>> call({required CancelToken cancelToken}) {
    return repositoryAbstraction.getBanners(cancelToken: cancelToken);
  }
}
