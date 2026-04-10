import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repository_abstraction.dart';

class GetLikesUseCase {
  final GetUserDataRepositoryAbstraction repoAbstraction;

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
