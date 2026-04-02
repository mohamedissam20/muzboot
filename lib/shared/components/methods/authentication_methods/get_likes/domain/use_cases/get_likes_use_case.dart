import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/components/methods/authentication_methods/get_likes/domain/repository_abstraction/get_likes_repo_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';

class GetLikesUseCase {
  final GetLikesRepoAbstraction repoAbstraction;

  GetLikesUseCase({required this.repoAbstraction});

  Future<Either<Failure, List<AddressHeadersAbstractClass>>> call({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getLikes(
      accessToken: accessToken,
      userId: userId,
      cancelToken: cancelToken,
    );
  }
}
