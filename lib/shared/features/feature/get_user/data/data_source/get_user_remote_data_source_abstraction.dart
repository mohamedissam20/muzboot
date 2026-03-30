import 'package:dio/dio.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

abstract class GetUserRemoteDataSourceAbstraction {
  Future<UserModel> getUser({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });
}

