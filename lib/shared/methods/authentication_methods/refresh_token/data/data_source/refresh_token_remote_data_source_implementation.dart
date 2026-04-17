import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/shared/failures/failure_abstract_class.dart';
import 'package:shopping/shared/failures/failure_mapper.dart';
import 'package:shopping/shared/methods/authentication_methods/refresh_token/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/shared/shared_entities_and_models/refresh_token/refresh_token_result_model.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

class RefreshTokenRemoteDataSourceImplementation
    implements RefreshTokenRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RefreshTokenRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<RefreshTokenResultModel> refreshToken({
    required String refreshToken,
    required CancelToken cancelToken,
  }) async {
    final Map<String, dynamic> data = {
      "grant_type": "refresh_token",
      "refresh_token": refreshToken,
    };

    final Either<Failure, Response> result = await dioHelper.post(
      url: "https://securetoken.googleapis.com/v1/token",
      data: data,
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      options: Options(
        headers: {"Content-Type": Headers.formUrlEncodedContentType},
      ),
      cancelToken: cancelToken,
    );

    return result.fold(
      (Failure failure) => throw FailureMapper.toException(failure),
      (Response response) => RefreshTokenResultModel.fromJson(response.data),
    );
  }
}
