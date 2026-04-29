import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/error/app_error.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/user_data/data/models/user_model.dart';

abstract class GetUserDataRemoteDataSourceAbstraction {
  Future<Either<AppError, List<AddressHeadersAbstractClass>>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<Either<AppError, UserModel>> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
