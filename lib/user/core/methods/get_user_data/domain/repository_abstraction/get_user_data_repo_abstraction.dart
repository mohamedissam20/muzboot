import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_entity.dart';

abstract class GetUserDataRepoAbstraction {
  Future<Either<Failure, (UserEntity, List<AddressHeadersAbstractClass>)>>
  getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
