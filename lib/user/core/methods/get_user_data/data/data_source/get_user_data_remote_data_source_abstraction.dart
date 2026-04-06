import 'package:dio/dio.dart';
import 'package:shopping/user/core/shared_entities_and_models/user/user/user_model.dart';

abstract class GetUserDataRemoteDataSourceAbstraction {
  Future<UserModel> getUserData({
    required String userId,
    required String accessToken,
    required CancelToken cancelToken,
  });
}
