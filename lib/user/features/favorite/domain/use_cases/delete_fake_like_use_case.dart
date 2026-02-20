import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

import '../repository_abstraction/favorite_repository_abstraction.dart';


class DeleteFakeLikeUseCase{
  final FavoriteRepositoryAbstraction repositoryAbstraction;
  const DeleteFakeLikeUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,Unit>> call({required String accessToken,required String userId,required AddressHeadersAbstractClass addressHeaders,required CancelToken cancelToken})=> repositoryAbstraction.deleteFakeLike(accessToken: accessToken,userId: userId,addressHeaders: addressHeaders, cancelToken: cancelToken);
}