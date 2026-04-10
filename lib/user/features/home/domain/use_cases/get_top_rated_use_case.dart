import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/item/real_values_abstract_class.dart';

import '../../../../../shared/failures/failure_abstract_class.dart';
import '../repository_abstraction/home_repository_abstraction.dart';

class GetTopRatedUseCase{
  final HomeRepositoryAbstraction repositoryAbstraction;
  const GetTopRatedUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<RealValuesAbstractClass>>> call({required String? accessToken,required CancelToken cancelToken})=> repositoryAbstraction.getTopRated(accessToken: accessToken, cancelToken: cancelToken);
}