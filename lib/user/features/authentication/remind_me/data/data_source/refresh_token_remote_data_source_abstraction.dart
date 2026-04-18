import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/remind_me/data/models/refresh_token_result_model.dart';

abstract class RefreshTokenRemoteDataSourceAbstraction {
  Future<RefreshTokenResultModel> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  });
}
