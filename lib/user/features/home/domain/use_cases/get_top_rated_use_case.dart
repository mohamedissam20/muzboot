import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../repository_abstraction/home_repository_abstraction.dart';

class GetTopRatedUseCase {
  final HomeRepositoryAbstraction repositoryAbstraction;

  const GetTopRatedUseCase({required this.repositoryAbstraction});

  Future<Either<AppError, List<RealValuesAbstractClass>>> call({
    required CancelToken cancelToken,
  }) {
    return repositoryAbstraction.getTopRated(cancelToken: cancelToken);
  }
}
