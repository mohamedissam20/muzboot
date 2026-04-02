import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';

import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/secure/secure_api_keys.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';

class RefreshTokenHelper {
  final Dio dio;
  RefreshTokenHelper({required this.dio});

  Future<Either<Failure, RefreshTokenResultModel>> refreshToken(
      {required String refreshToken, required CancelToken cancelToken}) async {
    final Map<String, dynamic> data = {
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
    };

    try {
      final Response result = await dio.post(
        "https://securetoken.googleapis.com/v1/token",
        data: data,
        queryParameters: {
          "key": SecureApiKeys.wepApiKey,
        },
        options: Options(
            headers: {
              "Content-Type": Headers.formUrlEncodedContentType,
            }),
        cancelToken: cancelToken,
      );

      final RefreshTokenResultModel loginModel =
          RefreshTokenResultModel.fromJson(result.data);

      return Right(loginModel);
    } on Exception catch (e) {
      return Left(FailureMapper.fromException(e));
    }
  }
}
