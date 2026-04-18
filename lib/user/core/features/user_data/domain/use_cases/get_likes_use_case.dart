import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';

import '../repository_abstraction/get_user_data_repository_abstraction.dart';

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
