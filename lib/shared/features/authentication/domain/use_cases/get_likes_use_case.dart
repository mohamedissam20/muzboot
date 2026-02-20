import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

import '../../../../failures/failure_abstract_class.dart';
import '../repository_abstraction/authentication_repo_abstraction.dart';

class GetLikesUseCase{
  final AuthenticationRepoAbstraction repositoryAbstraction;
  const GetLikesUseCase({required this.repositoryAbstraction});

  Future<Either<Failure,List<AddressHeadersAbstractClass>>> call({required String accessToken,required String userId,required CancelToken cancelToken})=> repositoryAbstraction.getLikes(accessToken: accessToken, userId: userId, cancelToken: cancelToken);
}