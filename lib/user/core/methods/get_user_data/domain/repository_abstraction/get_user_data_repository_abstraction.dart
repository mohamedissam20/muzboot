import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/shared_entities_and_models/address_headers/address_headers_abstract_class.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user_entity.dart';

abstract class GetUserDataRepositoryAbstraction {
  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserEntity>> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
