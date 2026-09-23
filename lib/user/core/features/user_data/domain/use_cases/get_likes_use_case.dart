import 'package:shopping/user/core/failures/failure.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import '../../../item/domain/entities/product_entities/product_address_headers_entity.dart';
import '../repository_abstraction/get_user_data_repository_abstraction.dart';

class GetLikesUseCase {
  final GetUserDataRepositoryAbstraction repoAbstraction;

  GetLikesUseCase({required this.repoAbstraction});

  Future<Either<Failure, List<ProductAddressHeadersEntity>>> call({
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
