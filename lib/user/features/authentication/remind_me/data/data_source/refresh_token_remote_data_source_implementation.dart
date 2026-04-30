import 'package:shopping/user/core/error/app_error.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/features/authentication/remind_me/data/data_source/refresh_token_remote_data_source_abstraction.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';

class RefreshTokenRemoteDataSourceImplementation
    implements RefreshTokenRemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RefreshTokenRemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<AppError, Response>> refreshToken({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) async {
    return await dioHelper.postAppError(
      url: "https://securetoken.googleapis.com/v1/token",
      data: data,
      queryParameters: {"key": SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      options: Options(
        headers: {"Content-Type": Headers.formUrlEncodedContentType},
      ),
      cancelToken: cancelToken,
    );
  }
}
