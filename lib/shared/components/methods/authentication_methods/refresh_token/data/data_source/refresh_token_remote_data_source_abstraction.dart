import 'package:dio/dio.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

abstract class RefreshTokenRemoteDataSourceAbstraction {
  Future<RefreshTokenResultModel> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}

