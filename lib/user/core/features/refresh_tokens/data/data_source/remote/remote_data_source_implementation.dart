import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import 'package:shopping/user/core/failures/failure.dart';
import 'package:shopping/user/core/services/remote/dio_helper.dart';
import 'package:shopping/user/core/services/remote/secure_api_keys.dart';
import 'package:shopping/user/core/features/refresh_tokens/data/data_source/remote/remote_data_source_abstraction.dart';

class RemoteDataSourceImplementation implements RemoteDataSourceAbstraction {
  final DioHelper dioHelper;

  RemoteDataSourceImplementation({required this.dioHelper});

  @override
  Future<Either<Failure, Response>> refreshSession({
    required Map<String, dynamic> data,
    required CancelToken cancelToken,
  }) {
    return dioHelper.post(
      url: 'https://securetoken.googleapis.com/v1/token',
      data: data,
      queryParameters: {'key': SecureApiKeys.wepApiKey},
      accessToken: NoAccessToken(),
      options: Options(
        headers: {'Content-Type': Headers.formUrlEncodedContentType},
        extra: {DioHelper.refreshSessionRequestExtraKey: true},
      ),
      cancelToken: cancelToken,
    );
  }
}
