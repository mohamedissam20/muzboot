import 'package:dio/dio.dart';
import 'package:shopping/user/core/features/item/domain/entities/abstract_classes/address_headers_abstract_class.dart';
import 'package:shopping/user/core/features/get_user_data/data/models/user_model.dart';

abstract class GetUserDataRemoteDataSourceAbstraction {
  Future<List<AddressHeadersAbstractClass>> getLikes({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });

  Future<UserModel> getUser({
    required String accessToken,
    required String userId,
    required CancelToken cancelToken,
  });
}
