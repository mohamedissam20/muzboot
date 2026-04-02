import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/core/methods/get_user_data/domain/repository_abstraction/get_user_data_repo_abstraction.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';

class GetUserDataUseCase {
  final GetUserDataRepoAbstraction repoAbstraction;

  GetUserDataUseCase({required this.repoAbstraction});

  Future<Either<Failure, (UserEntity, List<AddressHeadersAbstractClass>)>>
  call({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  }) {
    return repoAbstraction.getUserData(
      userId: userId,
      accessToken: accessToken,
      cancelToken: cancelToken,
    );
  }
}
