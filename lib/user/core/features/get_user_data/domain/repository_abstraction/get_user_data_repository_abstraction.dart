import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure_abstract_class.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/get_user_data/domain/emtities/user_entity.dart';

abstract class GetUserDataRepositoryAbstraction {
  Future<Either<Failure, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<Failure, UserEntity>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
