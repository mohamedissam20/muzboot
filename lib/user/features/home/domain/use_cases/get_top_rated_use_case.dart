import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/real_values_abstract_class.dart';

import '../../../../core/failures/failure_abstract_class.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetTopRatedUseCase {
  final HomeRepositoryAbstraction repositoryAbstraction;
  const GetTopRatedUseCase({required this.repositoryAbstraction});

  Future<Either<Failure, List<RealValuesAbstractClass>>> call({
    required CancelToken cancelToken,
  }) => repositoryAbstraction.getTopRated(cancelToken: cancelToken);
}
